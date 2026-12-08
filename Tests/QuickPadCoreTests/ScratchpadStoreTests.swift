import XCTest
import QuickPadCore

final class ScratchpadStoreTests: XCTestCase {
    private func withStore(_ test: (ScratchpadStore) throws -> Void) throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        try test(ScratchpadStore(url: dir.appendingPathComponent("nested/scratchpad.txt")))
    }

    func testMissingFileIsEmpty() throws {
        try withStore { XCTAssertEqual(try $0.load(), "") }
    }
    func testUnicodeAndNewlinesSurviveRelaunch() throws {
        try withStore { store in
            let text = "Merhaba İstanbul\n☐ Task\nこんにちは\n📝\n"
            try store.save(text)
            XCTAssertEqual(try ScratchpadStore(url: store.url).load(), text)
        }
    }
    func testClearPersists() throws {
        try withStore { store in
            try store.save("old text")
            try store.save("")
            XCTAssertEqual(try ScratchpadStore(url: store.url).load(), "")
        }
    }
    func testOverwriteTruncates() throws {
        try withStore { store in
            try store.save(String(repeating: "x", count: 100_000))
            try store.save("new")
            XCTAssertEqual(try store.load(), "new")
        }
    }
    func testInvalidUTF8IsNotSilentlyOverwritten() throws {
        try withStore { store in
            try store.save("valid")
            try Data([0xff, 0xfe, 0xff]).write(to: store.url)
            XCTAssertThrowsError(try store.load())
        }
    }
}
