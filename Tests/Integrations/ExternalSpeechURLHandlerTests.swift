import Foundation
import XCTest
@testable import SpeakPad

@MainActor
final class ExternalSpeechURLHandlerTests: XCTestCase {
    func testClipboardRouteSubmitsClipboardText() throws {
        let router = ExternalSpeechRouter()
        let clipboard = FakeExternalSpeechClipboardReader(text: "Clipboard text")
        let handler = ExternalSpeechURLHandler(
            parser: ExternalSpeechURLParser(),
            router: router,
            clipboard: clipboard
        )
        var received: [ExternalSpeechRequest] = []
        router.installHandler { received.append($0) }

        let didHandle = handler.handle(
            try XCTUnwrap(URL(string: "speakpad://clipboard"))
        )

        XCTAssertTrue(didHandle)
        XCTAssertEqual(received, [.speak(text: "Clipboard text")])
    }

    func testEmptyClipboardAndInvalidURLAreNotSubmitted() throws {
        let router = ExternalSpeechRouter()
        let clipboard = FakeExternalSpeechClipboardReader(text: "  \n")
        let handler = ExternalSpeechURLHandler(
            parser: ExternalSpeechURLParser(),
            router: router,
            clipboard: clipboard
        )
        var received: [ExternalSpeechRequest] = []
        router.installHandler { received.append($0) }

        XCTAssertFalse(
            handler.handle(try XCTUnwrap(URL(string: "speakpad://clipboard")))
        )
        XCTAssertFalse(
            handler.handle(try XCTUnwrap(URL(string: "speakpad://unknown")))
        )
        XCTAssertTrue(received.isEmpty)
    }
}

@MainActor
private final class FakeExternalSpeechClipboardReader: ExternalSpeechClipboardReading {
    let text: String?

    init(text: String?) {
        self.text = text
    }

    func readText() -> String? {
        text
    }
}
