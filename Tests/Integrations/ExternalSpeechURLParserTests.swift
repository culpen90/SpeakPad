import Foundation
import XCTest
@testable import SpeakPad

final class ExternalSpeechURLParserTests: XCTestCase {
    private let parser = ExternalSpeechURLParser()

    func testParsesPercentEncodedSpeakTextWithoutLosingContent() throws {
        let url = try XCTUnwrap(
            URL(string: "speakpad://speak?text=Hello%2C%20caf%C3%A9%20%26%20tea%20%F0%9F%8E%89")
        )

        XCTAssertEqual(
            try parser.parse(url),
            .request(.speak(text: "Hello, café & tea 🎉"))
        )
    }

    func testPreservesAPlusAsAPlus() throws {
        let url = try XCTUnwrap(URL(string: "speakpad://speak?text=one%2Btwo"))

        XCTAssertEqual(
            try parser.parse(url),
            .request(.speak(text: "one+two"))
        )
    }

    func testParsesControlAndClipboardActionsCaseInsensitively() throws {
        XCTAssertEqual(
            try parser.parse(try XCTUnwrap(URL(string: "SPEAKPAD://PAUSE"))),
            .request(.pause)
        )
        XCTAssertEqual(
            try parser.parse(try XCTUnwrap(URL(string: "speakpad://resume/"))),
            .request(.resume)
        )
        XCTAssertEqual(
            try parser.parse(try XCTUnwrap(URL(string: "speakpad://stop"))),
            .request(.stop)
        )
        XCTAssertEqual(
            try parser.parse(try XCTUnwrap(URL(string: "speakpad://clipboard"))),
            .speakClipboard
        )
    }

    func testRejectsMissingOrWhitespaceOnlyText() throws {
        XCTAssertThrowsError(
            try parser.parse(try XCTUnwrap(URL(string: "speakpad://speak")))
        ) { error in
            XCTAssertEqual(error as? ExternalSpeechURLParseError, .missingText)
        }
        XCTAssertThrowsError(
            try parser.parse(try XCTUnwrap(URL(string: "speakpad://speak?text=%20%09")))
        ) { error in
            XCTAssertEqual(error as? ExternalSpeechURLParseError, .missingText)
        }
    }

    func testRejectsDuplicateTextAndUnexpectedQueries() throws {
        XCTAssertThrowsError(
            try parser.parse(
                try XCTUnwrap(URL(string: "speakpad://speak?text=one&text=two"))
            )
        ) { error in
            XCTAssertEqual(error as? ExternalSpeechURLParseError, .duplicateText)
        }
        XCTAssertThrowsError(
            try parser.parse(
                try XCTUnwrap(URL(string: "speakpad://stop?text=anything"))
            )
        ) { error in
            XCTAssertEqual(error as? ExternalSpeechURLParseError, .unexpectedQuery)
        }
        XCTAssertThrowsError(
            try parser.parse(
                try XCTUnwrap(URL(string: "speakpad://speak?message=anything"))
            )
        ) { error in
            XCTAssertEqual(error as? ExternalSpeechURLParseError, .unexpectedQuery)
        }
    }

    func testAcceptsTextAtLimitAndRejectsTextOverLimit() throws {
        let acceptedText = String(
            repeating: "a",
            count: ExternalSpeechURLParser.maximumSpeakTextUTF8ByteCount
        )
        var acceptedComponents = URLComponents(string: "speakpad://speak")
        acceptedComponents?.queryItems = [URLQueryItem(name: "text", value: acceptedText)]
        let acceptedURL = try XCTUnwrap(acceptedComponents?.url)

        XCTAssertEqual(
            try parser.parse(acceptedURL),
            .request(.speak(text: acceptedText))
        )

        let rejectedText = acceptedText + "a"
        var rejectedComponents = URLComponents(string: "speakpad://speak")
        rejectedComponents?.queryItems = [URLQueryItem(name: "text", value: rejectedText)]
        let rejectedURL = try XCTUnwrap(rejectedComponents?.url)

        XCTAssertThrowsError(try parser.parse(rejectedURL)) { error in
            XCTAssertEqual(error as? ExternalSpeechURLParseError, .textTooLong)
        }
    }

    func testRejectsOtherSchemesActionsPathsAndFragments() throws {
        XCTAssertThrowsError(
            try parser.parse(try XCTUnwrap(URL(string: "https://speak?text=hello")))
        ) { error in
            XCTAssertEqual(error as? ExternalSpeechURLParseError, .unsupportedScheme)
        }
        XCTAssertThrowsError(
            try parser.parse(try XCTUnwrap(URL(string: "speakpad://dance")))
        ) { error in
            XCTAssertEqual(
                error as? ExternalSpeechURLParseError,
                .unsupportedAction("dance")
            )
        }
        XCTAssertThrowsError(
            try parser.parse(try XCTUnwrap(URL(string: "speakpad://stop/extra")))
        ) { error in
            XCTAssertEqual(error as? ExternalSpeechURLParseError, .unexpectedPath)
        }
        XCTAssertThrowsError(
            try parser.parse(try XCTUnwrap(URL(string: "speakpad://stop#later")))
        ) { error in
            XCTAssertEqual(error as? ExternalSpeechURLParseError, .unexpectedFragment)
        }
    }
}
