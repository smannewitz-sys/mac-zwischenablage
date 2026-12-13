import AppKit
import SwiftUI
import TenClipCore

/// Fenster, das über anderen Apps erscheint, ohne sie zu deaktivieren.
/// So bleibt der Textcursor in deiner App, und ⌘V landet danach genau dort.
final class QuickPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

@MainActor
final class QuickPanelState: ObservableObject {
    @Published var selection = 0
}

/// Öffnet und schließt das Schnellfenster und verarbeitet die Tasten darin.
@MainActor
final class QuickPanelController: NSObject, NSWindowDelegate {
    private unowned let model: AppModel
    private let state = QuickPanelState()
    private var panel: QuickPanel?
    private var keyMonitor: Any?

    init(model: AppModel) {
        self.model = model
    }

    var isVisible: Bool { panel?.isVisible ?? false }

    func toggle() {
        isVisible ? close() : show()
    }

    func show() {
        state.selection = 0
        let panel = panel ?? makePanel()
        self.panel = panel
        resize()
        position(panel)
        panel.makeKeyAndOrderFront(nil)
        if keyMonitor == nil {
            keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                guard let self, self.isVisible else { return event }
                return self.handle(event) ? nil : event
            }
        }
    }

    func close() {
        panel?.orderOut(nil)
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
            self.keyMonitor = nil
        }
    }

    // Klick außerhalb schließt das Fenster.
    func windowDidResignKey(_ notification: Notification) {
        close()
    }

    private func makePanel() -> QuickPanel {
        let panel = QuickPanel(
            contentRect: NSRect(x: 0, y: 0, width: 380, height: 200),
            styleMask: [.nonactivatingPanel, .titled, .fullSizeContentView],
            backing: .buffered,
            defer: true
        )
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        [.closeButton, .miniaturizeButton, .zoomButton].forEach { panel.standardWindowButton($0)?.isHidden = true }
        panel.level = .popUpMenu
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.delegate = self
        panel.contentView = NSHostingView(rootView: QuickPanelView(model: model, state: state) { [weak self] item in
            self?.choose(item)
        })
        return panel
    }

    private func resize() {
        guard let panel, let content = panel.contentView else { return }
        content.layoutSubtreeIfNeeded()
        panel.setContentSize(content.fittingSize)
    }

    /// Erscheint an der Mausposition, aber immer ganz auf dem Bildschirm.
    private func position(_ panel: NSPanel) {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) } ?? NSScreen.main
        let visible = screen?.visibleFrame ?? .zero
        let size = panel.frame.size
        var origin = NSPoint(x: mouse.x, y: mouse.y - size.height)
        origin.x = min(max(origin.x, visible.minX), visible.maxX - size.width)
        origin.y = min(max(origin.y, visible.minY), visible.maxY - size.height)
        panel.setFrameOrigin(origin)
    }

    private func choose(_ item: ClipItem) {
        close()
        model.paste(item)
    }

    /// Gibt `true` zurück, wenn die Taste verarbeitet wurde.
    private func handle(_ event: NSEvent) -> Bool {
        let items = model.items
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

        switch Int(event.keyCode) {
        case 53: // Esc
            close()
            return true
        case 36, 76: // Return, Enter
            if items.indices.contains(state.selection) { choose(items[state.selection]) }
            return true
        case 125: // ↓
            if !items.isEmpty { state.selection = min(state.selection + 1, items.count - 1) }
            return true
        case 126: // ↑
            state.selection = max(state.selection - 1, 0)
            return true
        case 51, 117: // ⌫, Entf
            if items.indices.contains(state.selection) {
                model.delete(items[state.selection])
                state.selection = min(state.selection, max(model.items.count - 1, 0))
                resize()
            }
            return true
        default:
            break
        }

        let characters = event.charactersIgnoringModifiers ?? ""
        if flags == .command, characters.lowercased() == "p" {
            if items.indices.contains(state.selection) { model.togglePin(items[state.selection]) }
            resize()
            return true
        }
        if flags.isDisjoint(with: [.command, .control, .option]), let digit = Int(characters), (0...9).contains(digit) {
            let index = digit == 0 ? 9 : digit - 1
            if items.indices.contains(index) { choose(items[index]) }
            return true
        }
        return false
    }
}

/// Inhalt des Schnellfensters.
struct QuickPanelView: View {
    @ObservedObject var model: AppModel
    @ObservedObject var state: QuickPanelState
    let onChoose: (ClipItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if model.items.isEmpty {
                Text("Noch nichts kopiert.")
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            } else {
                ForEach(Array(model.items.enumerated()), id: \.element.id) { index, item in
                    row(index: index, item: item)
                }
            }
            if let hint = model.hint {
                Text(hint).font(.callout).foregroundStyle(.orange)
            }
            Divider()
            Text("1–0 einfügen · ↑↓ ↩ · ⌘P anpinnen · ⌫ löschen · esc")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(10)
        .frame(width: 380)
    }

    private func row(index: Int, item: ClipItem) -> some View {
        let key = String((index + 1) % 10)
        let selected = index == state.selection
        return HStack(spacing: 8) {
            Text(key)
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(.secondary)
                .frame(width: 14)
            Text(ClipPreview.text(for: item))
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .leading)
            if item.isSensitive {
                Image(systemName: "key.fill").foregroundStyle(.secondary)
            } else if item.isPinned {
                Image(systemName: "pin.fill").foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 6)
        .background(RoundedRectangle(cornerRadius: 6).fill(selected ? Color.accentColor.opacity(0.25) : .clear))
        .contentShape(Rectangle())
        .onHover { if $0 { state.selection = index } }
        .onTapGesture { onChoose(item) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Eintrag \(key): \(ClipPreview.text(for: item))")
        .accessibilityAddTraits(.isButton)
    }
}

/// Einheitliche Kurzfassung eines Eintrags für Liste und Schnellfenster.
enum ClipPreview {
    static func text(for item: ClipItem) -> String {
        if item.isSensitive {
            return "•••••••• (Passwort, verschwindet nach \(Int(ClipHistory.sensitiveLifetime)) s)"
        }
        return item.text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\n", with: " ⏎ ")
    }
}
