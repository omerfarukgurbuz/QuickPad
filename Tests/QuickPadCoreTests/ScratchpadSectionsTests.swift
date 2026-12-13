import XCTest
@testable import QuickPadCore

final class ScratchpadSectionsTests: XCTestCase {
    func testPlainNotesRemainUnchanged() {
        let text = "old notes\n#hashtag\ninline # heading\n  # indented"
        XCTAssertTrue(ScratchpadSections.sections(in: text).isEmpty)
        XCTAssertEqual(ScratchpadSections.plainText(text), text)
    }

    func testSectionRangesAndPlainCopyWithUnicode() {
        let text = "intro\n# Flow 🚀\nfirst\nsecond\n# QuickPad\nlast"
        let sections = ScratchpadSections.sections(in: text)
        XCTAssertEqual(sections.count, 2)
        XCTAssertEqual(ScratchpadSections.copyText(for: sections[0], in: text), "Flow 🚀\nfirst\nsecond\n")
        XCTAssertEqual(ScratchpadSections.copyText(for: sections[1], in: text), "QuickPad\nlast")
        let deleted = (text as NSString).replacingCharacters(in: sections[0].range, with: "")
        XCTAssertEqual(deleted, "intro\n# QuickPad\nlast")
        XCTAssertEqual(ScratchpadSections.plainText(text), "intro\nFlow 🚀\nfirst\nsecond\nQuickPad\nlast")
    }

    func testEmptyHeadingAndCRLF() {
        let text = "# \r\n# Next\r\n"
        XCTAssertEqual(ScratchpadSections.sections(in: text).count, 2)
        XCTAssertEqual(ScratchpadSections.plainText(text), "\r\nNext\r\n")
        XCTAssertTrue(ScratchpadSections.lines(in: "").isEmpty)
    }
}
