import Foundation

/// Ein Eintrag im Verlauf (in Version M2 nur Text).
public struct ClipItem: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var text: String
    public var isPinned: Bool
    public var copiedAt: Date
    /// Vertraulich (z. B. Passwort): wird maskiert angezeigt, nie gespeichert,
    /// kann nicht angepinnt werden und verschwindet nach `ClipHistory.sensitiveLifetime`.
    public var isSensitive: Bool

    public init(id: UUID = UUID(), text: String, isPinned: Bool = false, copiedAt: Date = Date(), isSensitive: Bool = false) {
        self.id = id
        self.text = text
        self.isPinned = isPinned
        self.copiedAt = copiedAt
        self.isSensitive = isSensitive
    }

    private enum CodingKeys: String, CodingKey {
        case id, text, isPinned, copiedAt, isSensitive
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        text = try c.decode(String.self, forKey: .text)
        isPinned = try c.decode(Bool.self, forKey: .isPinned)
        copiedAt = try c.decode(Date.self, forKey: .copiedAt)
        isSensitive = try c.decodeIfPresent(Bool.self, forKey: .isSensitive) ?? false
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
    /// So lange bleibt ein vertraulicher Eintrag (Passwort) in TenClip, in Sekunden.
    public static let sensitiveLifetime: TimeInterval = 60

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
    public mutating func add(_ text: String, at date: Date = Date(), sensitive: Bool = false) -> AddResult {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return .ignoredEmpty
        }
        if sensitive {
            // Ein Passwort ersetzt einen gleichlautenden Eintrag, auch einen Pin, damit es nirgends dauerhaft bleibt.
            let existed = all.contains { $0.text == text }
            pinned.removeAll { $0.text == text }
            recent.removeAll { $0.text == text }
            recent.insert(ClipItem(text: text, copiedAt: date, isSensitive: true), at: 0)
            trim()
            return existed ? .movedToTop : .added
        }
        if let index = recent.firstIndex(where: { $0.text == text && $0.isSensitive }) {
            // Bereits als Passwort bekannt: bleibt vertraulich, die Frist läuft weiter.
            let item = recent.remove(at: index)
            recent.insert(item, at: 0)
            return .movedToTop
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
        case notAllowedForSensitive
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
        guard !recent[index].isSensitive else {
            return .notAllowedForSensitive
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

    /// Entfernt vertrauliche Einträge, die älter als `sensitiveLifetime` sind, und gibt sie zurück.
    @discardableResult
    public mutating func expireSensitive(now: Date = Date()) -> [ClipItem] {
        let expired = recent.filter { $0.isSensitive && now.timeIntervalSince($0.copiedAt) >= Self.sensitiveLifetime }
        guard !expired.isEmpty else { return [] }
        let ids = Set(expired.map(\.id))
        recent.removeAll { ids.contains($0.id) }
        return expired
    }

    /// Der Verlauf ohne vertrauliche Einträge. Nur dieser Teil wird gespeichert.
    public func withoutSensitive() -> ClipHistory {
        var copy = self
        copy.pinned.removeAll { $0.isSensitive }
        copy.recent.removeAll { $0.isSensitive }
        return copy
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
        pinned.removeAll { $0.isSensitive }
        recent.removeAll { $0.isSensitive }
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
