import XCTest
@testable import TenClipCore

final class SensitiveTests: XCTestCase {
    func testSensitiveCannotBePinned() {
        var history = ClipHistory()
        history.add("geheim", sensitive: true)
        XCTAssertEqual(history.togglePin(id: history.all[0].id), .notAllowedForSensitive)
        XCTAssertTrue(history.pinned.isEmpty)
    }

    func testSensitiveExpiresAfterSixtySeconds() {
        var history = ClipHistory()
        let start = Date(timeIntervalSince1970: 1_000)
        history.add("normal", at: start)
        history.add("geheim", at: start, sensitive: true)
        XCTAssertTrue(history.expireSensitive(now: start.addingTimeInterval(59)).isEmpty)
        let expired = history.expireSensitive(now: start.addingTimeInterval(60))
        XCTAssertEqual(expired.map(\.text), ["geheim"])
        XCTAssertEqual(history.all.map(\.text), ["normal"])
    }

    func testRecopyingPasswordDoesNotResetTimer() {
        var history = ClipHistory()
        let start = Date(timeIntervalSince1970: 1_000)
        history.add("geheim", at: start, sensitive: true)
        // Derselbe Text kommt nochmal, diesmal ohne Markierung (z. B. TenClip selbst hat ihn zurückgelegt)
        history.add("geheim", at: start.addingTimeInterval(30))
        XCTAssertEqual(history.all.first?.isSensitive, true)
        XCTAssertEqual(history.expireSensitive(now: start.addingTimeInterval(60)).count, 1)
    }

    func testPasswordReplacesSameTextPin() {
        var history = ClipHistory()
        history.add("geheim")
        history.togglePin(id: history.all[0].id)
        history.add("geheim", sensitive: true)
        XCTAssertTrue(history.pinned.isEmpty)
        XCTAssertEqual(history.all.count, 1)
        XCTAssertEqual(history.all[0].isSensitive, true)
    }

    func testSensitiveIsNeverSaved() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("TenClipTests-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        let storage = HistoryStorage(fileURL: dir.appendingPathComponent("history.json"))
        var history = ClipHistory()
        history.add("normal")
        history.add("geheim", sensitive: true)
        try storage.save(history)
        let raw = try String(contentsOf: storage.fileURL, encoding: .utf8)
        XCTAssertFalse(raw.contains("geheim"))
        XCTAssertEqual(storage.load().all.map(\.text), ["normal"])
    }

    func testOldFilesWithoutSensitiveFieldStillLoad() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("TenClipTests-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let url = dir.appendingPathComponent("history.json")
        let json = "{\"pinned\":[],\"recent\":[{\"id\":\"\(UUID().uuidString)\",\"text\":\"alt\",\"isPinned\":false,\"copiedAt\":0}]}"
        try Data(json.utf8).write(to: url)
        XCTAssertEqual(HistoryStorage(fileURL: url).load().all.map(\.text), ["alt"])
    }
}
