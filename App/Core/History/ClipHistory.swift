import Foundation

/// Ein Eintrag im Verlauf (in Version M2 nur Text).
public struct ClipItem: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var text: String
    public var isPinned: Bool
    public var copiedAt: Date

    public init(id: UUID = UUID(), text: String, isPinned: Bool = false, copiedAt: Date = Date()) {
        self.id = id
        self.text = text
        self.isPinned = isPinned
        self.copiedAt = copiedAt
    }
}

/// Der Verlauf mit festen Regeln (siehe docs/KONZEPT.md, Abschnitt 1):
/// - insgesamt höchstens `capacity` (10) Einträge
/// - davon höchstens `maxPins` (5) angepinnt (Variante A)
/// - FIFO: der älteste nicht angepinnte Eintrag fällt raus
/// - Duplikate wandern nach oben statt doppelt zu erscheinen
/// - leere Inhalte bzw. nur Leerzeichen werden ignoriert
public struct ClipHistory: Codable, Equatable, Sendable {
    public static let capacity = 10
    public static let maxPins = 5

    /// Angepinnte Einträge, in der Reihenfolge, in der sie angepinnt wurden.
    public private(set) var pinned: [ClipItem] = []
    /// Nicht angepinnte Einträge, neuester zuerst.
    public private(set) var recent: [ClipItem] = []

    public init() {}

    /// Alle Einträge in Anzeige-Reihenfolge: erst Pins, dann der Verlauf (neuester zuerst).
    public var all: [ClipItem] { pinned + recent }

    public enum AddResult: Equatable, Sendable {
        case added
        case movedToTop
        case alreadyPinned
        case ignoredEmpty
    }

    @discardableResult
    public mutating func add(_ text: String, at date: Date = Date()) -> AddResult {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return .ignoredEmpty
        }
        if pinned.contains(where: { $0.text == text }) {
            return .alreadyPinned
        }
        if let index = recent.firstIndex(where: { $0.text == text }) {
            var item = recent.remove(at: index)
            item.copiedAt = date
            recent.insert(item, at: 0)
            return .movedToTop
        }
        recent.insert(ClipItem(text: text, copiedAt: date), at: 0)
        trim()
        return .added
    }

    public enum PinResult: Equatable, Sendable {
        case pinned
        case unpinned
        case limitReached
        case notFound
    }

    /// Pinnt einen Eintrag an oder löst ihn wieder.
    @discardableResult
    public mutating func togglePin(id: UUID) -> PinResult {
        if let index = pinned.firstIndex(where: { $0.id == id }) {
            var item = pinned.remove(at: index)
            item.isPinned = false
            recent.insert(item, at: 0)
            trim()
            return .unpinned
        }
        guard let index = recent.firstIndex(where: { $0.id == id }) else {
            return .notFound
        }
        guard pinned.count < Self.maxPins else {
            return .limitReached
        }
        var item = recent.remove(at: index)
        item.isPinned = true
        pinned.append(item)
        return .pinned
    }

    public mutating func remove(id: UUID) {
        pinned.removeAll { $0.id == id }
        recent.removeAll { $0.id == id }
    }

    /// „Verlauf leeren“: Pins bleiben.
    public mutating func clearRecent() {
        recent.removeAll()
    }

    /// „Alles löschen“: auch Pins.
    public mutating func clearAll() {
        pinned.removeAll()
        recent.removeAll()
    }

    public func item(id: UUID) -> ClipItem? {
        all.first { $0.id == id }
    }

    /// Stellt die Regeln auch für geladene (evtl. von Hand veränderte) Daten sicher.
    public mutating func normalize() {
        if pinned.count > Self.maxPins {
            let overflow = pinned[Self.maxPins...].map { item -> ClipItem in
                var copy = item
                copy.isPinned = false
                return copy
            }
            pinned.removeSubrange(Self.maxPins...)
            recent.insert(contentsOf: overflow, at: 0)
        }
        for i in pinned.indices { pinned[i].isPinned = true }
        for i in recent.indices { recent[i].isPinned = false }
        trim()
    }

    private mutating func trim() {
        while pinned.count + recent.count > Self.capacity, !recent.isEmpty {
            recent.removeLast()
        }
    }
}
