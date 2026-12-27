import AppKit
import SwiftUI

/// Kleines Fenster mit den wichtigsten Tastenkürzeln (TenClip und macOS).
@MainActor
enum ShortcutsWindow {
    private static var window: NSWindow?

    static func show() {
        if window == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 460, height: 520),
                styleMask: [.titled, .closable],
                backing: .buffered,
                defer: false
            )
            window.title = String(localized: "Tastenkürzel")
            window.isReleasedWhenClosed = false
            window.contentView = NSHostingView(rootView: ShortcutsView())
            window.center()
            self.window = window
        }
        NSApp.activate()
        window?.makeKeyAndOrderFront(nil)
    }
}

private struct Shortcut: Identifiable {
    let keys: String
    let action: String
    var id: String { keys + action }
}

private struct ShortcutSection: Identifiable {
    let title: String
    let shortcuts: [Shortcut]
    var id: String { title }
}

struct ShortcutsView: View {
    // macOS-Kürzel laut Apple Support:
    // https://support.apple.com/102650 (Mac-Tastaturkurzbefehle)
    // https://support.apple.com/102646 (Bildschirmfoto auf dem Mac)
    private let sections: [ShortcutSection] = [
        ShortcutSection(title: String(localized: "TenClip"), shortcuts: [
            Shortcut(keys: "⌥⌘V", action: String(localized: "Schnellfenster öffnen")),
            Shortcut(keys: "1 … 9, 0", action: String(localized: "Eintrag 1 bis 10 einfügen")),
            Shortcut(keys: "↑ ↓  ↩", action: String(localized: "Eintrag auswählen und einfügen")),
            Shortcut(keys: "⇧↩", action: String(localized: "Ohne Formatierung einfügen")),
            Shortcut(keys: "⌘P", action: String(localized: "Eintrag anpinnen oder lösen")),
            Shortcut(keys: "⌫", action: String(localized: "Eintrag löschen")),
            Shortcut(keys: "esc", action: String(localized: "Schnellfenster schließen")),
        ]),
        ShortcutSection(title: String(localized: "Kopieren und Einfügen (macOS)"), shortcuts: [
            Shortcut(keys: "⌘C", action: String(localized: "Kopieren (auch Dateien im Finder)")),
            Shortcut(keys: "⌘X", action: String(localized: "Ausschneiden")),
            Shortcut(keys: "⌘V", action: String(localized: "Einfügen (auch Dateien im Finder)")),
            Shortcut(keys: "⌥⇧⌘V", action: String(localized: "Einfügen und Stil anpassen")),
            Shortcut(keys: "⌘Z", action: String(localized: "Widerrufen")),
            Shortcut(keys: "⌘A", action: String(localized: "Alles auswählen")),
        ]),
        ShortcutSection(title: String(localized: "Bildschirmfotos (macOS)"), shortcuts: [
            Shortcut(keys: "⇧⌘3", action: String(localized: "Ganzer Bildschirm als Datei")),
            Shortcut(keys: "⇧⌘4", action: String(localized: "Ausgewählter Bereich als Datei")),
            Shortcut(keys: "⇧⌘4, Leertaste", action: String(localized: "Fenster oder Menü als Datei")),
            Shortcut(keys: "⌃⇧⌘3", action: String(localized: "Ganzer Bildschirm in die Zwischenablage")),
            Shortcut(keys: "⌃⇧⌘4", action: String(localized: "Bereich in die Zwischenablage")),
            Shortcut(keys: "⇧⌘5", action: String(localized: "App „Bildschirmfoto“ (auch Bildschirmaufnahme)")),
        ]),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(sections) { section in
                VStack(alignment: .leading, spacing: 4) {
                    Text(section.title).font(.headline)
                    Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 3) {
                        ForEach(section.shortcuts) { shortcut in
                            GridRow {
                                Text(shortcut.keys)
                                    .font(.body.monospaced())
                                    .frame(minWidth: 130, alignment: .leading)
                                Text(shortcut.action)
                            }
                        }
                    }
                }
            }
            Text(String(localized: "Tipp: Mit ⌃ (Control) landet ein Bildschirmfoto direkt in der Zwischenablage und damit auch in TenClip."))
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(width: 460, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}
