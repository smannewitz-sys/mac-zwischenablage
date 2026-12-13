import CryptoKit
import Foundation

/// Speichert den Verlauf als JSON-Datei, lokal auf dem Mac.
/// Standardort: ~/Library/Application Support/TenClip/history.json
/// Bilder liegen als PNG im Unterordner `images/` daneben.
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
        // Passwörter landen nie auf der Festplatte.
        let data = try Self.encoder.encode(history.withoutSensitive())
        // .atomic: erst in eine Hilfsdatei schreiben, dann austauschen. So geht bei einem Absturz nichts kaputt.
        try data.write(to: fileURL, options: [.atomic])
        // Nur der eigene Benutzer darf die Datei lesen.
        try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: fileURL.path)
        // Gelöschtes sofort von der Platte entfernen (KONZEPT.md, Abschnitt 3).
        removeUnusedImages(keeping: history.withoutSensitive())
    }

    /// Ordner für Bilder.
    public var imagesDirectory: URL {
        fileURL.deletingLastPathComponent().appendingPathComponent("images", isDirectory: true)
    }

    public func imageURL(for image: ClipImage) -> URL {
        imagesDirectory.appendingPathComponent(image.fileName)
    }

    /// Prüfsumme (SHA-256) von Bilddaten, für die Erkennung doppelter Bilder.
    public static func hash(of data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    /// Legt PNG-Daten als Datei ab und gibt die Beschreibung für den Verlauf zurück.
    /// Gibt es das Bild schon (gleiche Prüfsumme), wird die vorhandene Datei weiterverwendet.
    public func storeImage(pngData: Data, hash: String, width: Int, height: Int) throws -> ClipImage {
        try FileManager.default.createDirectory(at: imagesDirectory, withIntermediateDirectories: true)
        let image = ClipImage(fileName: "\(hash).png", hash: hash, width: width, height: height)
        let url = imageURL(for: image)
        if !FileManager.default.fileExists(atPath: url.path) {
            try pngData.write(to: url, options: [.atomic])
            try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: url.path)
        }
        return image
    }

    /// Löscht Bilddateien, die zu keinem Eintrag mehr gehören (z. B. durch FIFO rausgefallen oder gelöscht).
    public func removeUnusedImages(keeping history: ClipHistory) {
        let used = Set(history.all.compactMap { $0.image?.fileName })
        guard let files = try? FileManager.default.contentsOfDirectory(atPath: imagesDirectory.path) else { return }
        for name in files where !used.contains(name) {
            try? FileManager.default.removeItem(at: imagesDirectory.appendingPathComponent(name))
        }
    }

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }()

    private static let decoder: JSONDecoder = {
        JSONDecoder()
    }()
}
