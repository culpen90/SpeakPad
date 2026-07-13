import XCTest
@testable import SpeakPad

final class TextStatisticsTests: XCTestCase {
    func testEmptyText() {
        XCTAssertEqual(
            TextStatistics(text: ""),
            TextStatistics(wordCount: 0, characterCount: 0)
        )
        XCTAssertEqual(TextStatistics(text: "").summary, "0 words • 0 characters")
    }

    func testMultilineUnicodeText() {
        let statistics = TextStatistics(text: "Hello,\nworld! 👨‍👩‍👧‍👦")

        XCTAssertEqual(statistics.wordCount, 2)
        XCTAssertEqual(statistics.characterCount, 15)
    }

    func testUserPerceivedCharacters() {
        XCTAssertEqual(TextStatistics(text: "👨‍👩‍👧‍👦").characterCount, 1)
        XCTAssertEqual(TextStatistics(text: "e\u{301}").characterCount, 1)
    }

    func testSingularSummary() {
        XCTAssertEqual(TextStatistics(text: "A").summary, "1 word • 1 character")
    }
}
