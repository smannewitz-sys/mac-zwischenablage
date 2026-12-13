import Foundation

/// Speichert den Verlauf als JSON-Datei, lokal auf dem Mac.
/// Standardort: ~/Library/Application Support/TenClip/history.json
public struct HistoryStorage: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public static func defaultLocation() -> HistoryStorage {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return HistoryStorage(fileURL: base.appendingPathComponent("TenClip", isDirectory: true)
            .appendingPathComponent("history.json"))
    }

    /// Lädt den gespeicherten Verlauf. Fehlt die Datei oder ist sie unlesbar, gibt es einen leeren Verlauf.
    public func load() -> ClipHistory {
        guard let data = try? Data(contentsOf: fileURL),
              var history = try? Self.decoder.decode(ClipHistory.self, from: data) else {
            return ClipHistory()
        }
        history.normalize()
        return history
    }

    public func save(_ history: ClipHistory) throws {
        let directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try Self.encoder.encode(history)
        // .atomic: erst in eine Hilfsdatei schreiben, dann austauschen. So geht bei einem Absturz nichts kaputt.
        try data.write(to: fileURL, options: [.atomic])
        // Nur der eigene Benutzer darf die Datei lesen.
        try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: fileURL.path)
    }

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
}
