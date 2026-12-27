import Foundation

/// Ein gespeichertes Bild (z. B. Screenshot). Die Bilddaten liegen als PNG-Datei neben der Verlaufsdatei.
public struct ClipImage: Codable, Equatable, Sendable {
    /// Dateiname im Bilder-Ordner, z. B. "3F2A….png".
    public var fileName: String
    /// Prüfsumme der Bilddaten, um doppelte Bilder zu erkennen.
    public var hash: String
    public var width: Int
    public var height: Int

    public init(fileName: String, hash: String, width: Int, height: Int) {
        self.fileName = fileName
        self.hash = hash
        self.width = width
        self.height = height
    }
}

/// Ein Eintrag im Verlauf: Text, Bild oder Dateien aus dem Finder.
public struct ClipItem: Codable, Equatable, Identifiable, Sendable {
    public enum Kind: Equatable, Sendable {
        case text, image, files
    }

    public let id: UUID
    /// Bei Text der Text. Bei Bildern und Dateien leer.
    public var text: String
    public var isPinned: Bool
    public var copiedAt: Date
    /// Vertraulich (z. B. Passwort): wird maskiert angezeigt, nie gespeichert,
    /// kann nicht angepinnt werden und verschwindet nach `ClipHistory.sensitiveLifetime`.
    public var isSensitive: Bool
    /// Gesetzt, wenn der Eintrag ein Bild ist.
    public var image: ClipImage?
    /// Gesetzt, wenn der Eintrag Dateien aus dem Finder sind. Gespeichert wird nur der Pfad, keine Kopie.
    public var filePaths: [String]?
    /// Formatierte Fassungen eines Textes (RTF, HTML), Schlüssel = Typ in der Zwischenablage.
    /// `nil` bei reinem Text, Bildern, Dateien und Passwörtern.
    public var formats: [String: Data]?

    /// Diese Formatierungen merkt sich TenClip, in der Reihenfolge, in der sie wieder eingefügt werden.
    public static let formatTypes = ["public.rtf", "public.html"]
    /// Größere Formatierungen (z. B. mit eingebetteten Bildern) werden weggelassen, der Text bleibt.
    public static let maxFormatBytes = 2_000_000

    /// Behält nur bekannte, nicht leere und nicht zu große Formatierungen.
    public static func usableFormats(_ formats: [String: Data]) -> [String: Data]? {
        let usable = formats.filter { type, data in
            formatTypes.contains(type) && !data.isEmpty && data.count <= maxFormatBytes
        }
        return usable.isEmpty ? nil : usable
    }

    public init(id: UUID = UUID(), text: String, isPinned: Bool = false, copiedAt: Date = Date(), isSensitive: Bool = false,
                formats: [String: Data]? = nil) {
        self.id = id
        self.text = text
        self.isPinned = isPinned
        self.copiedAt = copiedAt
        self.isSensitive = isSensitive
        self.formats = isSensitive ? nil : formats
    }

    public static func image(_ image: ClipImage, copiedAt: Date = Date()) -> ClipItem {
        var item = ClipItem(text: "", copiedAt: copiedAt)
        item.image = image
        return item
    }

    public static func files(_ paths: [String], copiedAt: Date = Date()) -> ClipItem {
        var item = ClipItem(text: "", copiedAt: copiedAt)
        item.filePaths = paths
        return item
    }

    public var kind: Kind {
        if image != nil { return .image }
        if let filePaths, !filePaths.isEmpty { return .files }
        return .text
    }

    /// Woran zwei gleiche Einträge erkannt werden.
    public var dedupKey: String {
        switch kind {
        case .text: return "text:" + text
        case .image: return "image:" + (image?.hash ?? "")
        case .files: return "files:" + (filePaths ?? []).joined(separator: "\n")
        }
    }

    var isEmpty: Bool {
        switch kind {
        case .text: return text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .image, .files: return false
        }
    }

    private enum CodingKeys: String, CodingKey {
        case id, text, isPinned, copiedAt, isSensitive, image, filePaths, formats
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        text = try c.decodeIfPresent(String.self, forKey: .text) ?? ""
        isPinned = try c.decode(Bool.self, forKey: .isPinned)
        copiedAt = try c.decode(Date.self, forKey: .copiedAt)
        isSensitive = try c.decodeIfPresent(Bool.self, forKey: .isSensitive) ?? false
        image = try c.decodeIfPresent(ClipImage.self, forKey: .image)
        filePaths = try c.decodeIfPresent([String].self, forKey: .filePaths)
        formats = try c.decodeIfPresent([String: Data].self, forKey: .formats)
    }
}

/// Der Verlauf mit festen Regeln (siehe docs/KONZEPT.md, Abschnitt 1):
/// - insgesamt höchstens `capacity` (10) Einträge
/// - davon höchstens `maxPins` (5) angepinnt (Variante A)
/// - FIFO: der älteste nicht angepinnte Eintrag fällt raus
/// - Duplikate wandern nach oben statt doppelt zu erscheinen
/// - leere Inhalte bzw. nur Leerzeichen werden ignoriert
/// - Bilder und Dateien folgen denselben Regeln wie Text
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

    /// Nimmt einen Text auf.
    @discardableResult
    public mutating func add(_ text: String, at date: Date = Date(), sensitive: Bool = false) -> AddResult {
        add(ClipItem(text: text, copiedAt: date, isSensitive: sensitive))
    }

    /// Nimmt einen Eintrag (Text, Bild oder Dateien) auf.
    @discardableResult
    public mutating func add(_ newItem: ClipItem) -> AddResult {
        guard !newItem.isEmpty else {
            return .ignoredEmpty
        }
        let key = newItem.dedupKey
        var newItem = newItem
        newItem.isPinned = false
        if newItem.isSensitive {
            // Ein Passwort ersetzt einen gleichlautenden Eintrag, auch einen Pin, damit es nirgends dauerhaft bleibt.
            let existed = all.contains { $0.dedupKey == key }
            pinned.removeAll { $0.dedupKey == key }
            recent.removeAll { $0.dedupKey == key }
            recent.insert(newItem, at: 0)
            trim()
            return existed ? .movedToTop : .added
        }
        if let index = recent.firstIndex(where: { $0.dedupKey == key && $0.isSensitive }) {
            // Bereits als Passwort bekannt: bleibt vertraulich, die Frist läuft weiter.
            let item = recent.remove(at: index)
            recent.insert(item, at: 0)
            return .movedToTop
        }
        if pinned.contains(where: { $0.dedupKey == key }) {
            return .alreadyPinned
        }
        if let index = recent.firstIndex(where: { $0.dedupKey == key }) {
            var item = recent.remove(at: index)
            item.copiedAt = newItem.copiedAt
            // Gleicher Text, neu kopiert: Es gilt die Formatierung der letzten Kopie.
            item.formats = newItem.formats
            recent.insert(item, at: 0)
            return .movedToTop
        }
        recent.insert(newItem, at: 0)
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

    /// Nur die Pins, für die Sicherungsdatei.
    public func pinsOnly() -> ClipHistory {
        var copy = withoutSensitive()
        copy.recent.removeAll()
        return copy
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
