import AppKit
import SwiftUI

/// Das eigene TenClip-Symbol in der Menüleiste.
/// Als Template-Bild färbt macOS es automatisch passend zu heller oder dunkler Menüleiste.
/// Fehlt die Bilddatei (z. B. beim Start mit `swift run`), wird ein Systemsymbol gezeigt.
struct MenuBarIcon: View {
    var body: some View {
        if let image = Self.loadTemplateImage() {
            Image(nsImage: image)
                .accessibilityLabel("TenClip")
        } else {
            Image(systemName: "list.clipboard")
                .accessibilityLabel("TenClip")
        }
    }

    private static func loadTemplateImage() -> NSImage? {
        guard let image = Bundle.main.image(forResource: "MenuBarIconTemplate") else { return nil }
        image.isTemplate = true
        image.size = NSSize(width: 18, height: 18)
        return image
    }
}
