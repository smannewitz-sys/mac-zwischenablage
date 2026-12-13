import AppKit
import TenClipCore

/// Beobachtet die Zwischenablage. macOS meldet Änderungen nicht von selbst,
/// darum wird zweimal pro Sekunde der Änderungszähler (`changeCount`) geprüft.
/// Der Inhalt wird nur gelesen, wenn sich der Zähler wirklich geändert hat.
@MainActor
final class ClipboardWatcher {
    private let pasteboard = NSPasteboard.general
    private let onText: (String) -> Void
    private var lastChangeCount: Int
    private var timer: Timer?

    init(onText: @escaping (String) -> Void) {
        self.onText = onText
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

    /// Schreibt Text in die Zwischenablage, ohne dass er als „neu kopiert“ erkannt wird.
    func write(_ text: String) {
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        lastChangeCount = pasteboard.changeCount
    }

    private func check() {
        let count = pasteboard.changeCount
        guard count != lastChangeCount else { return }
        lastChangeCount = count

        let types = (pasteboard.types ?? []).map(\.rawValue)
        guard !PasteboardFilter.shouldIgnore(types: types) else { return }
        guard let text = pasteboard.string(forType: .string) else { return }
        onText(text)
    }
}
