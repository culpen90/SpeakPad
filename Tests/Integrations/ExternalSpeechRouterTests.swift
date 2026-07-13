import XCTest
@testable import SpeakPad

@MainActor
final class ExternalSpeechRouterTests: XCTestCase {
    func testBuffersRequestsUntilHandlerIsInstalled() {
        let router = ExternalSpeechRouter()
        var received: [ExternalSpeechRequest] = []

        router.submit(.speak(text: "First"))
        router.submit(.pause)

        XCTAssertEqual(router.pendingRequestCount, 2)
        XCTAssertTrue(received.isEmpty)

        router.installHandler { received.append($0) }

        XCTAssertEqual(received, [.speak(text: "First"), .pause])
        XCTAssertEqual(router.pendingRequestCount, 0)
    }

    func testDeliversImmediatelyAfterHandlerIsInstalled() {
        let router = ExternalSpeechRouter()
        var received: [ExternalSpeechRequest] = []
        router.installHandler { received.append($0) }

        router.submit(.resume)
        router.submit(.stop)

        XCTAssertEqual(received, [.resume, .stop])
    }

    func testRemovingHandlerBuffersFutureRequests() {
        let router = ExternalSpeechRouter()
        var received: [ExternalSpeechRequest] = []
        router.installHandler { received.append($0) }
        router.submit(.pause)
        router.removeHandler()
        router.submit(.resume)

        XCTAssertEqual(received, [.pause])
        XCTAssertEqual(router.pendingRequestCount, 1)

        router.installHandler { received.append($0) }

        XCTAssertEqual(received, [.pause, .resume])
    }

    func testReentrantSubmissionPreservesFIFOOrdering() {
        let router = ExternalSpeechRouter()
        var received: [ExternalSpeechRequest] = []
        router.submit(.pause)
        router.submit(.resume)

        router.installHandler { request in
            received.append(request)
            if request == .pause {
                router.submit(.stop)
            }
        }

        XCTAssertEqual(received, [.pause, .resume, .stop])
    }
}
