import AppKit
import TenClipCore

/// Beobachtet die Zwischenablage. macOS meldet Änderungen nicht von selbst,
/// darum wird zweimal pro Sekunde der Änderungszähler (`changeCount`) geprüft.
/// Der Inhalt wird nur gelesen, wenn sich der Zähler wirklich geändert hat.
@MainActor
final class ClipboardWatcher {
    private let pasteboard = NSPasteboard.general
    private let onText: (String, Bool) -> Void
    private var lastChangeCount: Int
    private var timer: Timer?

    /// `onText(text, isSensitive)` wird bei jedem neu kopierten Text aufgerufen.
    init(onText: @escaping (String, Bool) -> Void) {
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
        guard let text = pasteboard.string(forType: .string) else { return }
        onText(text, decision == .sensitive)
    }
}
