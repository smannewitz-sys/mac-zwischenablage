import AppKit
import ApplicationServices
import Carbon.HIToolbox

/// Löst ⌘V in der App aus, in der du gerade arbeitest.
/// Dafür braucht TenClip die Freigabe unter Systemeinstellungen → Datenschutz & Sicherheit → Bedienungshilfen.
/// Ohne Freigabe liegt der Eintrag trotzdem in der Zwischenablage, und du drückst selbst ⌘V.
enum Paster {
    static var canPasteDirectly: Bool {
        AXIsProcessTrusted()
    }

    /// Zeigt die Systemabfrage für die Bedienungshilfen-Freigabe (macOS zeigt sie nur, solange noch nicht entschieden).
    static func requestPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    static func sendCommandV() {
        let source = CGEventSource(stateID: .combinedSessionState)
        let keyCode = CGKeyCode(kVK_ANSI_V)
        let down = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: true)
        let up = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: false)
        down?.flags = .maskCommand
        up?.flags = .maskCommand
        down?.post(tap: .cghidEventTap)
        up?.post(tap: .cghidEventTap)
    }
}
