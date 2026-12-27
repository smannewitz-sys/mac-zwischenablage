import AppKit
import SwiftUI
import TenClipCore

/// Verbindet Verlauf, Speicherung und Zwischenablage mit der Oberfläche.
@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var history: ClipHistory
    @Published private(set) var hint: String?
    @Published private(set) var hotkeyAvailable = true

    private let storage: HistoryStorage
    private var watcher: ClipboardWatcher?
    private var expiryTimer: Timer?
    private var hotkey: GlobalHotkey?
    private var quickPanel: QuickPanelController?
    private var hintTask: Task<Void, Never>?
    private var askedForPastePermission = false
    /// Für jedes Passwort: Stand der Zwischenablage, als es dort hineinkam.
    /// Nur wenn sich seitdem nichts geändert hat, wird die Zwischenablage nach 60 Sekunden geleert.
    private var sensitiveChangeCounts: [UUID: Int] = [:]

    init(storage: HistoryStorage = .defaultLocation()) {
        self.storage = storage
        self.history = storage.load()
        let watcher = ClipboardWatcher { [weak self] content in
            self?.didCapture(content)
        }
        self.watcher = watcher
        watcher.start()

        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.expirePasswords() }
        }
        RunLoop.main.add(timer, forMode: .common)
        expiryTimer = timer

        let quickPanel = QuickPanelController(model: self)
        self.quickPanel = quickPanel
        hotkey = GlobalHotkey {
            MainActor.assumeIsolated { quickPanel.toggle() }
        }
        hotkeyAvailable = hotkey != nil

        // Beim Beenden läuft die 60-Sekunden-Frist nicht weiter, darum ein Passwort sofort entfernen.
        NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.clearPasswordFromPasteboard() }
        }
    }

    var items: [ClipItem] { history.all }

    /// Zugriffsstatus der macOS-Datenschutzabfrage für die Zwischenablage (ab macOS 15.4).
    var pasteboardAccess: NSPasteboard.AccessBehavior {
        NSPasteboard.general.accessBehavior
    }

    func didCapture(_ content: CapturedContent) {
        switch content {
        case let .text(text, formats, sensitive):
            didCopy(text, formats: formats, sensitive: sensitive)
        case let .image(png, hash, width, height):
            do {
                let image = try storage.storeImage(pngData: png, hash: hash, width: width, height: height)
                history.add(.image(image))
                persist()
            } catch {
                showHint(String(localized: "Konnte das Bild nicht speichern."))
            }
        case let .files(paths):
            history.add(.files(paths))
            persist()
        }
    }

    /// Ort der Bilddatei eines Eintrags (nur bei Bildern).
    func imageURL(for item: ClipItem) -> URL? {
        item.image.map { storage.imageURL(for: $0) }
    }

    func didCopy(_ text: String, formats: [String: Data]?, sensitive: Bool) {
        guard history.add(ClipItem(text: text, isSensitive: sensitive, formats: formats)) != .ignoredEmpty else { return }
        if sensitive, let item = history.recent.first, item.isSensitive, let count = watcher?.changeCount {
            sensitiveChangeCounts[item.id] = count
        }
        persist()
    }

    /// Legt einen Eintrag in die Zwischenablage. Danach mit ⌘V einfügen.
    /// `plain`: Text ohne Formatierung.
    func copyToPasteboard(_ item: ClipItem, plain: Bool = false) {
        switch item.kind {
        case .text:
            watcher?.write(item.text, formats: plain ? nil : item.formats, sensitive: item.isSensitive)
        case .image:
            if let url = imageURL(for: item) { watcher?.writeImage(at: url) }
        case .files:
            watcher?.writeFiles(item.filePaths ?? [])
        }
        if item.isSensitive {
            // Die 60-Sekunden-Frist läuft weiter, sie wird nicht neu gestartet.
            history.add(item.text)
        } else {
            var touched = item
            touched.copiedAt = Date()
            history.add(touched)
        }
        if item.isSensitive, let count = watcher?.changeCount {
            sensitiveChangeCounts[item.id] = count
        }
        persist()
    }

    /// Legt den Eintrag in die Zwischenablage und fügt ihn direkt in die aktive App ein,
    /// sofern TenClip die Bedienungshilfen-Freigabe hat. Sonst bleibt er in der Zwischenablage (⌘V selbst drücken).
    func paste(_ item: ClipItem, plain: Bool = false) {
        copyToPasteboard(item, plain: plain)
        if Paster.canPasteDirectly {
            // Kurz warten, bis das Fenster zu ist und die andere App wieder Tastatureingaben bekommt.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                Paster.sendCommandV()
            }
        } else if !askedForPastePermission {
            askedForPastePermission = true
            Paster.requestPermission()
        }
    }

    /// Entfernt Passwörter nach 60 Sekunden aus TenClip und, falls noch unverändert, aus der Zwischenablage.
    private func expirePasswords() {
        let expired = history.expireSensitive()
        guard !expired.isEmpty else { return }
        for item in expired {
            if let count = sensitiveChangeCounts.removeValue(forKey: item.id), count == watcher?.changeCount {
                watcher?.clear()
            }
        }
        persist()
    }

    func togglePin(_ item: ClipItem) {
        switch history.togglePin(id: item.id) {
        case .limitReached:
            showHint(String(localized: "Höchstens \(ClipHistory.maxPins) Pins. Löse erst einen anderen."))
        case .notAllowedForSensitive:
            showHint(String(localized: "Passwörter können nicht angepinnt werden."))
        default:
            hint = nil
        }
        persist()
    }

    func delete(_ item: ClipItem) {
        if sensitiveChangeCounts.removeValue(forKey: item.id) == watcher?.changeCount, item.isSensitive {
            watcher?.clear()
        }
        history.remove(id: item.id)
        persist()
    }

    func clearRecent() {
        clearPasswordFromPasteboard()
        history.clearRecent()
        persist()
    }

    func clearAll() {
        clearPasswordFromPasteboard()
        history.clearAll()
        persist()
    }

    /// Leert die Zwischenablage, falls dort noch ein Passwort aus der Liste liegt.
    private func clearPasswordFromPasteboard() {
        if let count = watcher?.changeCount, sensitiveChangeCounts.values.contains(count) {
            watcher?.clear()
        }
        sensitiveChangeCounts.removeAll()
    }

    /// Zeigt einen Hinweis, der nach ein paar Sekunden von selbst verschwindet.
    private func showHint(_ text: String) {
        hint = text
        hintTask?.cancel()
        hintTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(5))
            guard !Task.isCancelled else { return }
            self?.hint = nil
        }
    }

    private func persist() {
        do {
            try storage.save(history)
        } catch {
            showHint(String(localized: "Konnte den Verlauf nicht speichern."))
        }
    }
}
