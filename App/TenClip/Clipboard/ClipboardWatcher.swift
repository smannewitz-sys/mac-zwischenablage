import AppKit
import TenClipCore
import UniformTypeIdentifiers

/// Was aus der Zwischenablage gelesen wurde.
enum CapturedContent {
    /// `formats`: formatierte Fassungen (RTF, HTML), falls vorhanden.
    case text(String, formats: [String: Data]?, sensitive: Bool)
    /// Bild, bereits als PNG umgewandelt. `hash` ist die Prüfsumme der PNG-Daten.
    case image(png: Data, hash: String, width: Int, height: Int)
    /// Dateien aus dem Finder (Pfade).
    case files([String])
}

/// Beobachtet die Zwischenablage. macOS meldet Änderungen nicht von selbst,
/// darum wird zweimal pro Sekunde der Änderungszähler (`changeCount`) geprüft.
/// Der Inhalt wird nur gelesen, wenn sich der Zähler wirklich geändert hat.
@MainActor
final class ClipboardWatcher {
    private let pasteboard = NSPasteboard.general
    private let onCapture: (CapturedContent) -> Void
    private var lastChangeCount: Int
    private var timer: Timer?
    private var recentApps = RecentApps()
    private var activationObserver: NSObjectProtocol?

    init(onCapture: @escaping (CapturedContent) -> Void) {
        self.onCapture = onCapture
        self.lastChangeCount = NSPasteboard.general.changeCount
    }

    func start() {
        timer?.invalidate()
        if activationObserver == nil {
            activationObserver = NSWorkspace.shared.notificationCenter.addObserver(
                forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
            ) { [weak self] notification in
                let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
                let bundleID = app?.bundleIdentifier
                MainActor.assumeIsolated { self?.recentApps.activated(bundleID) }
            }
        }
        let timer = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.check() }
        }
        timer.tolerance = 0.2
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    /// Aktueller Änderungszähler der Zwischenablage.
    var changeCount: Int { pasteboard.changeCount }

    /// Schreibt Text in die Zwischenablage, ohne dass er als „neu kopiert“ erkannt wird.
    /// Vertrauliches wird mit der Markierung `org.nspasteboard.ConcealedType` versehen,
    /// damit auch andere Zwischenablage-Apps es als Passwort erkennen.
    func write(_ text: String, formats: [String: Data]? = nil, sensitive: Bool = false) {
        pasteboard.clearContents()
        if let formats, !sensitive {
            for type in ClipItem.formatTypes {
                if let data = formats[type] {
                    pasteboard.setData(data, forType: NSPasteboard.PasteboardType(type))
                }
            }
        }
        pasteboard.setString(text, forType: .string)
        if sensitive {
            pasteboard.setString("", forType: NSPasteboard.PasteboardType("org.nspasteboard.ConcealedType"))
        }
        lastChangeCount = pasteboard.changeCount
    }

    /// Schreibt ein Bild (PNG-Datei) in die Zwischenablage, als PNG und TIFF, damit möglichst viele Apps es annehmen.
    func writeImage(at url: URL) {
        guard let png = try? Data(contentsOf: url) else { return }
        let item = NSPasteboardItem()
        item.setData(png, forType: .png)
        if let tiff = NSBitmapImageRep(data: png)?.tiffRepresentation {
            item.setData(tiff, forType: .tiff)
        }
        pasteboard.clearContents()
        pasteboard.writeObjects([item])
        lastChangeCount = pasteboard.changeCount
    }

    /// Schreibt Dateiverweise in die Zwischenablage, ähnlich wie ⌘C im Finder.
    /// Damit möglichst viele Apps etwas damit anfangen können, kommen dazu:
    /// - der Dateiname als Text,
    /// - die ältere Dateiliste (`NSFilenamesPboardType`), die manche Apps noch lesen,
    /// - bei genau einer Bilddatei zusätzlich die Bilddaten (PNG/TIFF), z. B. für Chat- und Browser-Eingabefelder.
    func writeFiles(_ paths: [String]) {
        let urls = paths.map { URL(fileURLWithPath: $0) }
        let items: [NSPasteboardItem] = urls.map { url in
            let item = NSPasteboardItem()
            item.setString(url.absoluteString, forType: .fileURL)
            item.setString(url.lastPathComponent, forType: .string)
            return item
        }
        if let first = items.first {
            first.setPropertyList(paths, forType: NSPasteboard.PasteboardType("NSFilenamesPboardType"))
            if urls.count == 1, let imageData = Self.imageData(forFileAt: urls[0]) {
                first.setData(imageData.png, forType: .png)
                first.setData(imageData.tiff, forType: .tiff)
            }
        }
        pasteboard.clearContents()
        pasteboard.writeObjects(items)
        lastChangeCount = pasteboard.changeCount
    }

    /// Bilddaten einer Bilddatei (z. B. JPEG, PNG, HEIC), sonst `nil`.
    private static func imageData(forFileAt url: URL) -> (png: Data, tiff: Data)? {
        guard let type = UTType(filenameExtension: url.pathExtension), type.conforms(to: .image),
              let data = try? Data(contentsOf: url),
              let rep = NSBitmapImageRep(data: data),
              let png = rep.representation(using: .png, properties: [:]),
              let tiff = rep.tiffRepresentation else {
            return nil
        }
        return (png, tiff)
    }

    /// Leert die Zwischenablage, ohne dass das als neuer Inhalt zählt.
    func clear() {
        pasteboard.clearContents()
        lastChangeCount = pasteboard.changeCount
    }

    private func check() {
        let sourceApps = recentApps.take(frontmost: NSWorkspace.shared.frontmostApplication?.bundleIdentifier)
        let count = pasteboard.changeCount
        guard count != lastChangeCount else { return }
        lastChangeCount = count

        let types = (pasteboard.types ?? []).map(\.rawValue)
        // Kopiert wurde (fast immer) aus einer App, die seit der letzten Prüfung vorne war.
        let decision = PasteboardFilter.decide(types: types, sourceApps: sourceApps)
        guard decision != .ignore else { return }

        if decision == .sensitive {
            if let text = pasteboard.string(forType: .string) {
                onCapture(.text(text, formats: nil, sensitive: true))
            }
            return
        }

        // 1. Dateien aus dem Finder
        if let urls = pasteboard.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL],
           !urls.isEmpty {
            // Der Finder legt teils Datei-Referenzen ab (file:///.file/id=…). Für die Anzeige und das
            // spätere Einfügen brauchen wir den echten Pfad.
            let paths = urls.map { (($0 as NSURL).filePathURL ?? $0).path }
            onCapture(.files(paths))
            return
        }
        // 2. Text. Hat ein Inhalt Text und Bild (z. B. Tabellen aus Excel), zählt der Text.
        if let text = pasteboard.string(forType: .string),
           !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            onCapture(.text(text, formats: readFormats(), sensitive: false))
            return
        }
        // 3. Bilder, z. B. Screenshots in die Zwischenablage
        if let image = readImage() {
            onCapture(image)
        }
    }

    /// Formatierte Fassungen des kopierten Textes (RTF, HTML), falls die App welche mitliefert.
    private func readFormats() -> [String: Data]? {
        var formats: [String: Data] = [:]
        for type in ClipItem.formatTypes {
            formats[type] = pasteboard.data(forType: NSPasteboard.PasteboardType(type))
        }
        return ClipItem.usableFormats(formats)
    }

    private func readImage() -> CapturedContent? {
        guard let data = pasteboard.data(forType: .png) ?? pasteboard.data(forType: .tiff),
              let rep = NSBitmapImageRep(data: data),
              let png = rep.representation(using: .png, properties: [:]) else {
            return nil
        }
        return .image(png: png, hash: HistoryStorage.hash(of: png), width: rep.pixelsWide, height: rep.pixelsHigh)
    }
}
