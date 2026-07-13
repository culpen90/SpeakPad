import AppKit
import XCTest
@testable import SpeakPad

@MainActor
final class SpeakPadServicesProviderTests: XCTestCase {
    func testServiceSubmitsPlainText() {
        let router = ExternalSpeechRouter()
        let provider = SpeakPadServicesProvider(router: router)
        let pasteboard = makePasteboard(containing: "Selected text")
        var received: [ExternalSpeechRequest] = []
        var serviceError: NSString?
        router.installHandler { received.append($0) }

        withUnsafeMutablePointer(to: &serviceError) { pointer in
            provider.speakText(
                pasteboard,
                userData: nil,
                error: AutoreleasingUnsafeMutablePointer(pointer)
            )
        }

        XCTAssertNil(serviceError)
        XCTAssertEqual(received, [.speak(text: "Selected text")])
    }

    private func makePasteboard(containing text: String) -> NSPasteboard {
        let pasteboard = NSPasteboard(
            name: NSPasteboard.Name("SpeakPadServicesProviderTests-\(UUID().uuidString)")
        )
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        return pasteboard
    }
}
