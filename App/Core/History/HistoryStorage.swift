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

    /// Sicherung der Pins, falls die Verlaufsdatei beschädigt ist. Enthält nur, was gerade angepinnt ist.
    public var pinsBackupURL: URL {
        fileURL.deletingLastPathComponent().appendingPathComponent("pins-backup.json")
    }

    /// Lädt den gespeicherten Verlauf. Fehlt die Datei, gibt es einen leeren Verlauf.
    /// Ist sie beschädigt, kommen wenigstens die Pins aus der Sicherung zurück.
    public func load() -> ClipHistory {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return ClipHistory() }
        return read(fileURL) ?? read(pinsBackupURL) ?? ClipHistory()
    }

    private func read(_ url: URL) -> ClipHistory? {
        guard let data = try? Data(contentsOf: url),
              var history = try? Self.decoder.decode(ClipHistory.self, from: data) else {
            return nil
        }
        history.normalize()
        return history
    }

    public func save(_ history: ClipHistory) throws {
        let directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        // Passwörter landen nie auf der Festplatte.
        try write(history.withoutSensitive(), to: fileURL)
        try updatePinsBackup(history.pinsOnly())
        // Gelöschtes sofort von der Platte entfernen (KONZEPT.md, Abschnitt 3).
        removeUnusedImages(keeping: history.withoutSensitive())
    }

    private func write(_ history: ClipHistory, to url: URL) throws {
        let data = try Self.encoder.encode(history)
        // .atomic: erst in eine Hilfsdatei schreiben, dann austauschen. So geht bei einem Absturz nichts kaputt.
        try data.write(to: url, options: [.atomic])
        // Nur der eigene Benutzer darf die Datei lesen.
        try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: url.path)
    }

    /// Hält die Sicherung auf dem Stand der Pins. Gelöste oder gelöschte Pins verschwinden auch dort sofort.
    private func updatePinsBackup(_ pins: ClipHistory) throws {
        if !pins.pinned.isEmpty {
            try write(pins, to: pinsBackupURL)
        } else if FileManager.default.fileExists(atPath: pinsBackupURL.path) {
            try FileManager.default.removeItem(at: pinsBackupURL)
        }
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
