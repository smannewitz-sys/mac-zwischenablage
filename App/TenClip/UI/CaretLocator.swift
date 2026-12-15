import AppKit
import ApplicationServices

/// Findet die Position des Textcursors in der App, die gerade vorne ist.
/// Nutzt die Bedienungshilfen-Schnittstelle (dieselbe Freigabe wie fürs direkte Einfügen).
/// Viele Apps (z. B. manche Browser oder Electron-Apps) geben die Position nicht heraus;
/// dann gibt es `nil`, und das Schnellfenster erscheint an der Maus.
enum CaretLocator {
    /// Rechteck des Cursors in Bildschirmkoordinaten von AppKit (Ursprung unten links).
    static func caretRect() -> NSRect? {
        guard AXIsProcessTrusted() else { return nil }
        let system = AXUIElementCreateSystemWide()
        // Hängt eine App, nicht lange warten.
        AXUIElementSetMessagingTimeout(system, 0.1)

        var focusedValue: CFTypeRef?
        guard AXUIElementCopyAttributeValue(system, kAXFocusedUIElementAttribute as CFString, &focusedValue) == .success,
              let focusedValue, CFGetTypeID(focusedValue) == AXUIElementGetTypeID() else { return nil }
        let focused = focusedValue as! AXUIElement
        AXUIElementSetMessagingTimeout(focused, 0.1)

        var rangeValue: CFTypeRef?
        guard AXUIElementCopyAttributeValue(focused, kAXSelectedTextRangeAttribute as CFString, &rangeValue) == .success,
              let rangeValue else { return nil }

        var boundsValue: CFTypeRef?
        guard AXUIElementCopyParameterizedAttributeValue(
            focused, kAXBoundsForRangeParameterizedAttribute as CFString, rangeValue, &boundsValue
        ) == .success, let boundsValue, CFGetTypeID(boundsValue) == AXValueGetTypeID() else { return nil }

        var rect = CGRect.zero
        guard AXValueGetValue(boundsValue as! AXValue, .cgRect, &rect) else { return nil }
        // Manche Apps melden ein leeres Rechteck bei (0, 0): dann lieber die Maus nehmen.
        guard rect.height > 0, rect.origin != .zero else { return nil }

        // Bedienungshilfen zählen von oben links (Hauptbildschirm), AppKit von unten links.
        guard let mainHeight = NSScreen.screens.first?.frame.height else { return nil }
        let converted = NSRect(x: rect.minX, y: mainHeight - rect.maxY, width: max(rect.width, 1), height: rect.height)
        // Nur verwenden, wenn der Punkt wirklich auf einem Bildschirm liegt.
        guard NSScreen.screens.contains(where: { $0.frame.intersects(converted) }) else { return nil }
        return converted
    }
}
