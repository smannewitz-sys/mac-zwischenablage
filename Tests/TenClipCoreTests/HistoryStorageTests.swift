import XCTest
@testable import TenClipCore

final class HistoryStorageTests: XCTestCase {
    private var directory: URL!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("TenClipTests-\(UUID().uuidString)", isDirectory: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: directory)
    }

    func testPinsSurviveRestart() throws {
        let storage = HistoryStorage(fileURL: directory.appendingPathComponent("history.json"))
        var history = ClipHistory()
        history.add("bleibt")
        history.add("normal")
        history.togglePin(id: history.all.first { $0.text == "bleibt" }!.id)
        try storage.save(history)

        // „Neustart“: frisch laden
        let loaded = HistoryStorage(fileURL: storage.fileURL).load()
        XCTAssertEqual(loaded, history)
        XCTAssertEqual(loaded.pinned.map(\.text), ["bleibt"])
    }

    func testMissingFileGivesEmptyHistory() {
        let storage = HistoryStorage(fileURL: directory.appendingPathComponent("gibt-es-nicht.json"))
        XCTAssertTrue(storage.load().all.isEmpty)
    }

    func testBrokenFileGivesEmptyHistory() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent("history.json")
        try Data("kaputt".utf8).write(to: url)
        XCTAssertTrue(HistoryStorage(fileURL: url).load().all.isEmpty)
    }

    func testTooManyPinsAreRepairedOnLoad() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent("history.json")
        let pins = (1...7).map { i in
            "{\"id\":\"\(UUID().uuidString)\",\"text\":\"P\(i)\",\"isPinned\":true,\"copiedAt\":0}"
        }.joined(separator: ",")
        try Data("{\"pinned\":[\(pins)],\"recent\":[]}".utf8).write(to: url)
        let loaded = HistoryStorage(fileURL: url).load()
        XCTAssertEqual(loaded.pinned.count, ClipHistory.maxPins)
        XCTAssertEqual(loaded.recent.count, 2)
        XCTAssertTrue(loaded.recent.allSatisfy { !$0.isPinned })
    }

    func testPinsComeBackWhenFileIsBroken() throws {
        let storage = HistoryStorage(fileURL: directory.appendingPathComponent("history.json"))
        var history = ClipHistory()
        history.add("wichtig")
        history.togglePin(id: history.all[0].id)
        history.add("normal")
        try storage.save(history)
        try Data("kaputt".utf8).write(to: storage.fileURL)
        let loaded = storage.load()
        XCTAssertEqual(loaded.pinned, history.pinned)
        XCTAssertTrue(loaded.recent.isEmpty)
    }

    func testBackupHoldsOnlyCurrentPins() throws {
        let storage = HistoryStorage(fileURL: directory.appendingPathComponent("history.json"))
        var history = ClipHistory()
        history.add("wichtig")
        history.togglePin(id: history.all[0].id)
        history.add("normal")
        try storage.save(history)
        XCTAssertFalse(try String(contentsOf: storage.pinsBackupURL, encoding: .utf8).contains("normal"))
        // Pin gelöscht: auch die Sicherung ist sofort weg.
        history.clearAll()
        try storage.save(history)
        XCTAssertFalse(FileManager.default.fileExists(atPath: storage.pinsBackupURL.path))
    }
}
