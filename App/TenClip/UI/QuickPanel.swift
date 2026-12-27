import AppKit
import Combine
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
    private var hintObserver: AnyCancellable?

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
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered,
            defer: true
        )
        // Ohne Titelleiste: Eine nur ausgeblendete hält oben einen leeren Streifen frei.
        // Hintergrund, runde Ecken und Rand zeichnet QuickPanelView selbst.
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .popUpMenu
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.delegate = self
        panel.contentView = NSHostingView(rootView: QuickPanelView(model: model, state: state) { [weak self] item in
            self?.choose(item)
        })
        // Hinweise kommen und gehen von selbst: Fenstergröße nachziehen.
        hintObserver = model.$hint.removeDuplicates().dropFirst().receive(on: DispatchQueue.main).sink { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, self.isVisible else { return }
                self.resize()
            }
        }
        return panel
    }

    private func resize() {
        guard let panel, let content = panel.contentView else { return }
        content.layoutSubtreeIfNeeded()
        panel.setContentSize(content.fittingSize)
        panel.invalidateShadow()
    }

    /// Erscheint direkt unter der Textstelle (Cursor im Textfeld), wenn die App sie verrät.
    /// Sonst an der Mausposition. Immer ganz auf dem Bildschirm; passt es unten nicht, dann darüber.
    private func position(_ panel: NSPanel) {
        let size = panel.frame.size
        let anchor: NSRect
        if let caret = CaretLocator.caretRect() {
            anchor = caret
        } else {
            let mouse = NSEvent.mouseLocation
            anchor = NSRect(x: mouse.x, y: mouse.y, width: 0, height: 0)
        }
        let center = NSPoint(x: anchor.midX, y: anchor.midY)
        let screen = NSScreen.screens.first { NSMouseInRect(center, $0.frame, false) } ?? NSScreen.main
        let visible = screen?.visibleFrame ?? .zero
        let gap: CGFloat = 4
        var origin = NSPoint(x: anchor.minX, y: anchor.minY - gap - size.height)
        if origin.y < visible.minY {
            origin.y = anchor.maxY + gap
        }
        origin.x = min(max(origin.x, visible.minX), visible.maxX - size.width)
        origin.y = min(max(origin.y, visible.minY), visible.maxY - size.height)
        panel.setFrameOrigin(origin)
    }

    private func choose(_ item: ClipItem, plain: Bool = false) {
        close()
        model.paste(item, plain: plain)
    }

    /// Gibt `true` zurück, wenn die Taste verarbeitet wurde.
    private func handle(_ event: NSEvent) -> Bool {
        let items = model.items
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

        switch Int(event.keyCode) {
        case 53: // Esc
            close()
            return true
        case 36, 76: // Return, Enter; mit ⇧ ohne Formatierung
            if items.indices.contains(state.selection) {
                choose(items[state.selection], plain: flags.contains(.shift))
            }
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

    private static let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if model.items.isEmpty {
                Text(String(localized: "Noch nichts kopiert."))
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            } else {
                let items = Array(model.items.enumerated())
                let pinned = items.filter { $0.element.isPinned }
                let recent = items.filter { !$0.element.isPinned }
                if !pinned.isEmpty {
                    SectionTitle(text: String(localized: "Angepinnt"))
                    ForEach(pinned, id: \.element.id) { index, item in
                        row(index: index, item: item)
                    }
                    if !recent.isEmpty {
                        Divider()
                    }
                }
                ForEach(recent, id: \.element.id) { index, item in
                    row(index: index, item: item)
                }
            }
            if let hint = model.hint {
                Text(hint).font(.callout).foregroundStyle(.orange)
            }
            Divider()
            Text(String(localized: "1–0 einfügen · ↑↓ ↩ · ⌘P anpinnen · ⌫ löschen · esc"))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(10)
        .frame(width: 380)
        .background(Self.shape.fill(Color(nsColor: .windowBackgroundColor)))
        .overlay(Self.shape.strokeBorder(Color(nsColor: .separatorColor), lineWidth: 1))
    }

    private func row(index: Int, item: ClipItem) -> some View {
        let key = String((index + 1) % 10)
        let selected = index == state.selection
        return HStack(spacing: 8) {
            Text(key)
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(.secondary)
                .frame(width: 14)
            ClipThumbnail(item: item, model: model)
            Text(ClipPreview.text(for: item))
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .leading)
            TimeLabel(date: item.copiedAt)
                .fixedSize()
            if item.isPinned {
                Image(systemName: "pin.fill")
                    .foregroundStyle(.secondary)
                    .frame(width: 16)
            }
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 6)
        .background(RoundedRectangle(cornerRadius: 6).fill(selected ? Color.accentColor.opacity(0.25) : .clear))
        .contentShape(Rectangle())
        .onHover { if $0 { state.selection = index } }
        .onTapGesture { onChoose(item) }
        .help(ClipTooltip.text(for: item))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(localized: "Eintrag \(key): \(ClipPreview.text(for: item))"))
        .accessibilityAddTraits(.isButton)
    }
}
