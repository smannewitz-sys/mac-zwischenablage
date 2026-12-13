import AppKit
import TenClipCore

/// Was aus der Zwischenablage gelesen wurde.
enum CapturedContent {
    case text(String, sensitive: Bool)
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

    init(onCapture: @escaping (CapturedContent) -> Void) {
        self.onCapture = onCapture
        self.lastChangeCount = NSPasteboard.general.changeCount
    }

    func start() {
        timer?.invalidate()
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
    func write(_ text: String, sensitive: Bool = false) {
        pasteboard.clearContents()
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

    /// Schreibt Dateiverweise in die Zwischenablage (wie ⌘C im Finder).
    func writeFiles(_ paths: [String]) {
        pasteboard.clearContents()
        pasteboard.writeObjects(paths.map { URL(fileURLWithPath: $0) as NSURL })
        lastChangeCount = pasteboard.changeCount
    }

    /// Leert die Zwischenablage, ohne dass das als neuer Inhalt zählt.
    func clear() {
        pasteboard.clearContents()
        lastChangeCount = pasteboard.changeCount
    }

    private func check() {
        let count = pasteboard.changeCount
        guard count != lastChangeCount else { return }
        lastChangeCount = count

        let types = (pasteboard.types ?? []).map(\.rawValue)
        // Die App im Vordergrund ist (fast immer) die, aus der kopiert wurde.
        let sourceApp = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
        let decision = PasteboardFilter.decide(types: types, sourceApp: sourceApp)
        guard decision != .ignore else { return }

        if decision == .sensitive {
            if let text = pasteboard.string(forType: .string) {
                onCapture(.text(text, sensitive: true))
            }
            return
        }

        // 1. Dateien aus dem Finder
        if let urls = pasteboard.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL],
           !urls.isEmpty {
            onCapture(.files(urls.map(\.path)))
            return
        }
        // 2. Text. Hat ein Inhalt Text und Bild (z. B. Tabellen aus Excel), zählt der Text.
        if let text = pasteboard.string(forType: .string),
           !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            onCapture(.text(text, sensitive: false))
            return
        }
        // 3. Bilder, z. B. Screenshots in die Zwischenablage
        if let image = readImage() {
            onCapture(image)
        }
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
