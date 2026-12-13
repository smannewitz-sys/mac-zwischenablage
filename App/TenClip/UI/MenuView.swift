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
                Text("⌥⌘V ist schon von einer anderen App belegt. Das Schnellfenster lässt sich gerade nicht öffnen.")
                    .font(.callout)
                    .foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !Paster.canPasteDirectly {
                pastePermissionRow
            }
            if model.items.isEmpty {
                Text("Noch nichts kopiert. Kopiere einen Text mit ⌘C, dann erscheint er hier.")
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
        }
        .padding(12)
        .frame(width: 360)
    }

    private var header: some View {
        HStack {
            Text("TenClip").font(.headline)
            Spacer()
            Text("Schnellfenster: ⌥⌘V")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var accessWarning: some View {
        Text("macOS erlaubt TenClip gerade nicht, die Zwischenablage zu lesen. Bitte in den Systemeinstellungen unter „Datenschutz & Sicherheit“ erlauben.")
            .font(.callout)
            .foregroundStyle(.red)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var pastePermissionRow: some View {
        HStack(alignment: .top) {
            Text("Direkt einfügen ist aus. Gerade legt TenClip den Eintrag nur in die Zwischenablage.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
            Button("Einschalten") { Paster.requestPermission() }
                .controlSize(.small)
        }
    }

    private var footer: some View {
        HStack {
            Button("Verlauf leeren") { model.clearRecent() }
                .help("Löscht alle Einträge außer den angepinnten")
            Button("Alles löschen") { model.clearAll() }
                .help("Löscht auch die angepinnten Einträge")
            Spacer()
            Button("Beenden") { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        }
        .controlSize(.small)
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
            .accessibilityLabel("Eintrag \(key): \(preview)")

            if item.isSensitive {
                Image(systemName: "key.fill")
                    .foregroundStyle(.secondary)
                    .help("Passwort: wird nicht gespeichert und nach \(Int(ClipHistory.sensitiveLifetime)) Sekunden gelöscht")
                    .accessibilityLabel("Passwort")
            } else {
                Button {
                    model.togglePin(item)
                } label: {
                    Image(systemName: item.isPinned ? "pin.fill" : "pin")
                }
                .buttonStyle(.borderless)
                .help(item.isPinned ? "Lösen" : "Anpinnen")
                .accessibilityLabel(item.isPinned ? "Lösen" : "Anpinnen")
                .opacity(item.isPinned || hovering ? 1 : 0.3)
            }

            Button {
                model.delete(item)
            } label: {
                Image(systemName: "xmark")
            }
            .buttonStyle(.borderless)
            .help("Löschen")
            .accessibilityLabel("Löschen")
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
