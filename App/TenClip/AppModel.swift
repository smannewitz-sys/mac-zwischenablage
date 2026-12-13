import AppKit
import SwiftUI
import TenClipCore

/// Verbindet Verlauf, Speicherung und Zwischenablage mit der Oberfläche.
@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var history: ClipHistory
    @Published var hint: String?

    private let storage: HistoryStorage
    private var watcher: ClipboardWatcher?

    init(storage: HistoryStorage = .defaultLocation()) {
        self.storage = storage
        self.history = storage.load()
        let watcher = ClipboardWatcher { [weak self] text in
            self?.didCopy(text)
        }
        self.watcher = watcher
        watcher.start()
    }

    var items: [ClipItem] { history.all }

    /// Zugriffsstatus der macOS-Datenschutzabfrage für die Zwischenablage (ab macOS 15.4).
    var pasteboardAccess: NSPasteboard.AccessBehavior {
        NSPasteboard.general.accessBehavior
    }

    func didCopy(_ text: String) {
        if history.add(text) != .ignoredEmpty {
            persist()
        }
    }

    /// Legt einen Eintrag in die Zwischenablage. Danach mit ⌘V einfügen.
    func copyToPasteboard(_ item: ClipItem) {
        watcher?.write(item.text)
        history.add(item.text)
        persist()
    }

    func togglePin(_ item: ClipItem) {
        switch history.togglePin(id: item.id) {
        case .limitReached:
            hint = "Höchstens \(ClipHistory.maxPins) Pins. Löse erst einen anderen."
        default:
            hint = nil
        }
        persist()
    }

    func delete(_ item: ClipItem) {
        history.remove(id: item.id)
        persist()
    }

    func clearRecent() {
        history.clearRecent()
        persist()
    }

    func clearAll() {
        history.clearAll()
        persist()
    }

    private func persist() {
        do {
            try storage.save(history)
        } catch {
            hint = "Konnte den Verlauf nicht speichern."
        }
    }
}
