import AppKit
import SwiftUI
import TenClipCore

/// Das Fenster, das sich beim Klick auf das Menüleisten-Symbol öffnet.
struct MenuView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            header
            if model.pasteboardAccess == .alwaysDeny {
                accessWarning
            }
            if !model.hotkeyAvailable {
                Text(String(localized: "⌥⌘V ist schon von einer anderen App belegt. Das Schnellfenster lässt sich gerade nicht öffnen."))
                    .font(.callout)
                    .foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !Paster.canPasteDirectly {
                pastePermissionRow
            }
            if model.items.isEmpty {
                Text(String(localized: "Noch nichts kopiert. Kopiere einen Text mit ⌘C, dann erscheint er hier."))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 12)
            } else {
                VStack(spacing: 2) {
                    ForEach(Array(model.items.enumerated()), id: \.element.id) { index, item in
                        ClipRow(number: index, item: item, model: model)
                    }
                }
            }
            if let hint = model.hint {
                Text(hint)
                    .font(.callout)
                    .foregroundStyle(.orange)
            }
            Divider()
            footer
            HStack {
                Button(String(localized: "Tastenkürzel …")) { ShortcutsWindow.show() }
                    .buttonStyle(.link)
                    .font(.caption)
                Spacer()
                versionRow
            }
        }
        .padding(12)
        .frame(width: 360)
    }

    private var header: some View {
        HStack {
            Text("TenClip").font(.headline)
            Spacer()
            Text(String(localized: "Schnellfenster: ⌥⌘V"))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var accessWarning: some View {
        Text(String(localized: "macOS erlaubt TenClip gerade nicht, die Zwischenablage zu lesen. Bitte in den Systemeinstellungen unter „Datenschutz & Sicherheit“ erlauben."))
            .font(.callout)
            .foregroundStyle(.red)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var pastePermissionRow: some View {
        HStack(alignment: .top) {
            Text(String(localized: "Direkt einfügen ist aus. Gerade legt TenClip den Eintrag nur in die Zwischenablage."))
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
            Button(String(localized: "Einschalten")) { Paster.requestPermission() }
                .controlSize(.small)
        }
    }

    private var footer: some View {
        HStack {
            Button(String(localized: "Verlauf leeren")) { model.clearRecent() }
                .help(String(localized: "Löscht alle Einträge außer den angepinnten"))
            Button(String(localized: "Alles löschen")) { model.clearAll() }
                .help(String(localized: "Löscht auch die angepinnten Einträge"))
            Spacer()
            Button(String(localized: "Beenden")) { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        }
        .controlSize(.small)
    }

    /// Kleine Versionszeile ganz unten. Ein Klick öffnet das Fenster „Über TenClip“.
    private var versionRow: some View {
        Button {
            NSApp.activate()
            NSApp.orderFrontStandardAboutPanel(nil)
        } label: {
            Text(String(localized: "TenClip Version \(AppVersion.text)"))
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .buttonStyle(.plain)
        .help(String(localized: "Über TenClip"))
    }
}

/// Versionsnummer aus Info.plist, z. B. „1.1.0 (42)“.
enum AppVersion {
    static var text: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        guard let build = info?["CFBundleVersion"] as? String, build != "1" else { return version }
        return "\(version) (\(build))"
    }
}

/// Eine Zeile in der Liste: Nummer, Textvorschau, Pin- und Löschknopf.
private struct ClipRow: View {
    let number: Int
    let item: ClipItem
    @ObservedObject var model: AppModel
    @State private var hovering = false

    /// 1, 2, … 9, 0 (wie auf der Tastatur).
    private var key: String { String((number + 1) % 10) }

    var body: some View {
        HStack(spacing: 8) {
            Button {
                NSApp.keyWindow?.close()
                model.paste(item)
            } label: {
                HStack(spacing: 8) {
                    Text(key)
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .frame(width: 14)
                    ClipThumbnail(item: item, model: model)
                    Text(preview)
                        .lineLimit(2)
                        .truncationMode(.tail)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .keyboardShortcut(KeyEquivalent(Character(key)), modifiers: [])
            .accessibilityLabel(String(localized: "Eintrag \(key): \(preview)"))

            if item.isSensitive {
                Image(systemName: "key.fill")
                    .foregroundStyle(.secondary)
                    .help(String(localized: "Passwort: wird nicht gespeichert und nach \(Int(ClipHistory.sensitiveLifetime)) Sekunden gelöscht"))
                    .accessibilityLabel(String(localized: "Passwort"))
            } else {
                Button {
                    model.togglePin(item)
                } label: {
                    Image(systemName: item.isPinned ? "pin.fill" : "pin")
                }
                .buttonStyle(.borderless)
                .help(item.isPinned ? String(localized: "Lösen") : String(localized: "Anpinnen"))
                .accessibilityLabel(item.isPinned ? String(localized: "Lösen") : String(localized: "Anpinnen"))
                .opacity(item.isPinned || hovering ? 1 : 0.3)
            }

            Button {
                model.delete(item)
            } label: {
                Image(systemName: "xmark")
            }
            .buttonStyle(.borderless)
            .help(String(localized: "Löschen"))
            .accessibilityLabel(String(localized: "Löschen"))
            .opacity(hovering ? 1 : 0.3)
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 6)
        .background(RoundedRectangle(cornerRadius: 6).fill(hovering ? Color.accentColor.opacity(0.15) : .clear))
        .onHover { hovering = $0 }
    }

    private var preview: String {
        ClipPreview.text(for: item)
    }
}
