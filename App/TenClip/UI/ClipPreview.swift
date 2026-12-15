import AppKit
import SwiftUI
import TenClipCore

/// Einheitliche Kurzfassung eines Eintrags für Liste und Schnellfenster.
enum ClipPreview {
    static func text(for item: ClipItem) -> String {
        if item.isSensitive {
            return String(localized: "•••••••• (Passwort, verschwindet nach \(Int(ClipHistory.sensitiveLifetime)) s)")
        }
        switch item.kind {
        case .text:
            return item.text
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "\n", with: " ⏎ ")
        case .image:
            guard let image = item.image else { return String(localized: "Bild") }
            return String(localized: "Bild \(image.width) × \(image.height)")
        case .files:
            let paths = item.filePaths ?? []
            let first = paths.first.map { URL(fileURLWithPath: $0).lastPathComponent } ?? String(localized: "Datei")
            let missing = paths.contains { !FileManager.default.fileExists(atPath: $0) }
            var text = paths.count > 1 ? String(localized: "\(first) + \(paths.count - 1) weitere") : first
            if missing { text += String(localized: " (nicht mehr vorhanden)") }
            return text
        }
    }
}

/// Symbol bzw. Vorschaubild links neben dem Eintrag: Text, Bild, Datei oder Passwort.
/// Alle Arten nutzen denselben Platz, damit die Liste ruhig und bündig aussieht.
struct ClipThumbnail: View {
    let item: ClipItem
    @ObservedObject var model: AppModel

    static let size = CGSize(width: 34, height: 24)

    var body: some View {
        content
            .frame(width: Self.size.width, height: Self.size.height)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        if item.isSensitive {
            Image(systemName: "key.fill").foregroundStyle(.secondary)
        } else {
            switch item.kind {
            case .text:
                Image(systemName: "text.alignleft").foregroundStyle(.secondary)
            case .image:
                if let url = model.imageURL(for: item), let image = ThumbnailCache.shared.image(for: url) {
                    Image(nsImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 3))
                } else {
                    Image(systemName: "photo").foregroundStyle(.secondary)
                }
            case .files:
                Image(nsImage: NSWorkspace.shared.icon(forFile: item.filePaths?.first ?? "/"))
                    .resizable()
                    .frame(width: 20, height: 20)
            }
        }
    }
}

/// Wann ein Eintrag kopiert wurde: bis 60 Minuten „vor … Min.“, danach Uhrzeit,
/// an früheren Tagen zusätzlich Tag und Monat (nie das Jahr).
enum ClipTime {
    private static let time: DateFormatter = {
        let formatter = DateFormatter()
        formatter.setLocalizedDateFormatFromTemplate("jmm")
        return formatter
    }()

    private static let day: DateFormatter = {
        let formatter = DateFormatter()
        formatter.setLocalizedDateFormatFromTemplate("dM")
        return formatter
    }()

    static func text(for date: Date, now: Date = Date()) -> String {
        let minutes = Int(now.timeIntervalSince(date) / 60)
        if minutes < 1 { return String(localized: "gerade eben") }
        if minutes < 60 { return String(localized: "vor \(minutes) Min.") }
        if Calendar.current.isDate(date, inSameDayAs: now) { return time.string(from: date) }
        return "\(day.string(from: date)) \(time.string(from: date))"
    }
}

/// Längere Fassung für den Tooltip beim Darüberfahren.
enum ClipTooltip {
    static func text(for item: ClipItem) -> String {
        if item.isSensitive { return ClipPreview.text(for: item) }
        switch item.kind {
        case .text:
            let text = item.text.trimmingCharacters(in: .whitespacesAndNewlines)
            return text.count > 600 ? String(text.prefix(600)) + " …" : text
        case .image:
            return ClipPreview.text(for: item)
        case .files:
            return (item.filePaths ?? []).joined(separator: "\n")
        }
    }
}

/// Merkt sich verkleinerte Vorschaubilder, damit die Liste schnell bleibt.
@MainActor
final class ThumbnailCache {
    static let shared = ThumbnailCache()
    private let cache = NSCache<NSURL, NSImage>()

    func image(for url: URL) -> NSImage? {
        if let cached = cache.object(forKey: url as NSURL) { return cached }
        guard let full = NSImage(contentsOf: url) else { return nil }
        let maxSide: CGFloat = 88
        let scale = min(1, maxSide / max(full.size.width, full.size.height, 1))
        let size = NSSize(width: full.size.width * scale, height: full.size.height * scale)
        let thumb = NSImage(size: size, flipped: false) { rect in
            full.draw(in: rect)
            return true
        }
        cache.setObject(thumb, forKey: url as NSURL)
        return thumb
    }
}
