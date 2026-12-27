import XCTest
@testable import TenClipCore

final class FormatTests: XCTestCase {
    private let rtf = ["public.rtf": Data("{\\rtf1 fett}".utf8)]

    func testFormatsSurviveRestart() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("TenClipTests-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        let storage = HistoryStorage(fileURL: dir.appendingPathComponent("history.json"))
        var history = ClipHistory()
        history.add(ClipItem(text: "fett", formats: rtf))
        try storage.save(history)
        XCTAssertEqual(storage.load().all.first?.formats, rtf)
    }

    func testLatestCopyDecidesFormatting() {
        var history = ClipHistory()
        history.add(ClipItem(text: "gleich", formats: rtf))
        history.add("gleich")
        XCTAssertEqual(history.all.count, 1)
        XCTAssertNil(history.all[0].formats)
        history.add(ClipItem(text: "gleich", formats: rtf))
        XCTAssertEqual(history.all.count, 1)
        XCTAssertEqual(history.all[0].formats, rtf)
    }

    func testPasswordsHaveNoFormats() {
        XCTAssertNil(ClipItem(text: "geheim", isSensitive: true, formats: rtf).formats)
    }

    func testUnknownEmptyAndHugeFormatsAreDropped() {
        XCTAssertEqual(ClipItem.usableFormats(rtf), rtf)
        XCTAssertNil(ClipItem.usableFormats([
            "public.rtf": Data(),
            "public.html": Data(count: ClipItem.maxFormatBytes + 1),
            "com.beispiel.unbekannt": Data([1]),
        ]))
    }
}
