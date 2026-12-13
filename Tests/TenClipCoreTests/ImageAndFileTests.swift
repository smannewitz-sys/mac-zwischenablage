import XCTest
@testable import TenClipCore

final class ImageAndFileTests: XCTestCase {
    private var directory: URL!
    private var storage: HistoryStorage!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("TenClipTests-\(UUID().uuidString)", isDirectory: true)
        storage = HistoryStorage(fileURL: directory.appendingPathComponent("history.json"))
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: directory)
    }

    private func storeImage(_ bytes: String) throws -> ClipImage {
        let data = Data(bytes.utf8)
        return try storage.storeImage(pngData: data, hash: HistoryStorage.hash(of: data), width: 10, height: 20)
    }

    func testImageIsAddedAndKindIsImage() throws {
        var history = ClipHistory()
        history.add(.image(try storeImage("bild-a")))
        XCTAssertEqual(history.all.first?.kind, .image)
        XCTAssertEqual(history.all.first?.image?.width, 10)
    }

    func testSameImageMovesToTop() throws {
        var history = ClipHistory()
        history.add(.image(try storeImage("bild-a")))
        history.add("text")
        XCTAssertEqual(history.add(.image(try storeImage("bild-a"))), .movedToTop)
        XCTAssertEqual(history.all.count, 2)
        XCTAssertEqual(history.all.first?.kind, .image)
    }

    func testFilesAreDeduplicatedByPath() {
        var history = ClipHistory()
        history.add(.files(["/Users/x/a.pdf"]))
        XCTAssertEqual(history.add(.files(["/Users/x/a.pdf"])), .movedToTop)
        history.add(.files(["/Users/x/a.pdf", "/Users/x/b.pdf"]))
        XCTAssertEqual(history.all.count, 2)
        XCTAssertEqual(history.all.first?.kind, .files)
    }

    func testTextThatLooksLikeImageKeyIsNotConfused() throws {
        var history = ClipHistory()
        let image = try storeImage("bild-a")
        history.add(.image(image))
        XCTAssertEqual(history.add(image.hash), .added)
        XCTAssertEqual(history.all.count, 2)
    }

    func testImagesAndPinsSurviveRestart() throws {
        var history = ClipHistory()
        history.add(.image(try storeImage("bild-a")))
        history.togglePin(id: history.all[0].id)
        history.add(.files(["/Users/x/a.pdf"]))
        try storage.save(history)
        let loaded = HistoryStorage(fileURL: storage.fileURL).load()
        XCTAssertEqual(loaded, history)
        XCTAssertTrue(FileManager.default.fileExists(atPath: storage.imageURL(for: loaded.pinned[0].image!).path))
    }

    func testDroppedImageFileIsDeleted() throws {
        var history = ClipHistory()
        let first = try storeImage("erstes-bild")
        history.add(.image(first))
        try storage.save(history)
        XCTAssertTrue(FileManager.default.fileExists(atPath: storage.imageURL(for: first).path))
        // 10 neue Texte schieben das Bild per FIFO raus
        for i in 1...10 { history.add("Text \(i)") }
        try storage.save(history)
        XCTAssertFalse(FileManager.default.fileExists(atPath: storage.imageURL(for: first).path))
    }

    func testDeletedImageFileIsRemoved() throws {
        var history = ClipHistory()
        let image = try storeImage("weg")
        history.add(.image(image))
        try storage.save(history)
        history.remove(id: history.all[0].id)
        try storage.save(history)
        XCTAssertFalse(FileManager.default.fileExists(atPath: storage.imageURL(for: image).path))
    }
}
