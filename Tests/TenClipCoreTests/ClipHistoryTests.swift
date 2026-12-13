import XCTest
@testable import TenClipCore

final class ClipHistoryTests: XCTestCase {
    func testNewestIsOnTop() {
        var history = ClipHistory()
        history.add("eins")
        history.add("zwei")
        XCTAssertEqual(history.all.map(\.text), ["zwei", "eins"])
    }

    func testEleventhEntryDropsOldest() {
        var history = ClipHistory()
        for i in 1...11 { history.add("Text \(i)") }
        XCTAssertEqual(history.all.count, 10)
        XCTAssertEqual(history.all.first?.text, "Text 11")
        XCTAssertFalse(history.all.contains { $0.text == "Text 1" })
    }

    func testPinnedEntriesAreNeverDropped() {
        var history = ClipHistory()
        history.add("wichtig")
        let id = history.all[0].id
        XCTAssertEqual(history.togglePin(id: id), .pinned)
        for i in 1...30 { history.add("Text \(i)") }
        XCTAssertEqual(history.all.count, 10)
        XCTAssertEqual(history.pinned.map(\.text), ["wichtig"])
        XCTAssertEqual(history.recent.count, 9)
    }

    func testSixthPinIsRejected() {
        var history = ClipHistory()
        for i in 1...6 { history.add("Text \(i)") }
        let ids = history.recent.map(\.id)
        for id in ids.prefix(5) {
            XCTAssertEqual(history.togglePin(id: id), .pinned)
        }
        XCTAssertEqual(history.togglePin(id: ids[5]), .limitReached)
        XCTAssertEqual(history.pinned.count, 5)
    }

    func testFivePinsLeaveFiveSlotsForHistory() {
        var history = ClipHistory()
        for i in 1...5 { history.add("Pin \(i)") }
        for id in history.recent.map(\.id) { history.togglePin(id: id) }
        for i in 1...20 { history.add("Text \(i)") }
        XCTAssertEqual(history.pinned.count, 5)
        XCTAssertEqual(history.recent.count, 5)
        XCTAssertEqual(history.recent.first?.text, "Text 20")
    }

    func testDuplicateMovesToTop() {
        var history = ClipHistory()
        history.add("a")
        history.add("b")
        history.add("c")
        XCTAssertEqual(history.add("a"), .movedToTop)
        XCTAssertEqual(history.all.map(\.text), ["a", "c", "b"])
    }

    func testDuplicateOfPinnedStaysPinned() {
        var history = ClipHistory()
        history.add("a")
        history.togglePin(id: history.all[0].id)
        XCTAssertEqual(history.add("a"), .alreadyPinned)
        XCTAssertEqual(history.all.count, 1)
    }

    func testEmptyAndWhitespaceAreIgnored() {
        var history = ClipHistory()
        XCTAssertEqual(history.add(""), .ignoredEmpty)
        XCTAssertEqual(history.add("   \n\t "), .ignoredEmpty)
        XCTAssertTrue(history.all.isEmpty)
    }

    func testUnpinMovesBackToHistory() {
        var history = ClipHistory()
        history.add("a")
        let id = history.all[0].id
        history.togglePin(id: id)
        XCTAssertEqual(history.togglePin(id: id), .unpinned)
        XCTAssertTrue(history.pinned.isEmpty)
        XCTAssertEqual(history.recent.first?.isPinned, false)
    }

    func testClearRecentKeepsPins() {
        var history = ClipHistory()
        history.add("a")
        history.add("b")
        history.togglePin(id: history.all.first { $0.text == "a" }!.id)
        history.clearRecent()
        XCTAssertEqual(history.all.map(\.text), ["a"])
        history.clearAll()
        XCTAssertTrue(history.all.isEmpty)
    }

    func testRemove() {
        var history = ClipHistory()
        history.add("a")
        history.add("b")
        history.remove(id: history.all[0].id)
        XCTAssertEqual(history.all.map(\.text), ["a"])
    }
}
