import XCTest
@testable import SpeakPad

@MainActor
final class EditorModelTests: XCTestCase {
    func testPrimaryActionTracksPlaybackState() {
        let engine = FakeSpeechEngine()
        let controller = SpeechController(engine: engine)
        let model = EditorModel(speechController: controller)
        model.text = "Read this"

        model.performPrimaryAction()
        XCTAssertEqual(model.primaryButtonTitle, "Pause")

        model.performPrimaryAction()
        XCTAssertEqual(model.primaryButtonTitle, "Resume")

        model.performPrimaryAction()
        XCTAssertEqual(model.primaryButtonTitle, "Pause")
    }

    func testEditingDoesNotRestartCurrentSpeech() {
        let engine = FakeSpeechEngine()
        let model = EditorModel(speechController: SpeechController(engine: engine))
        model.text = "First version"
        model.performPrimaryAction()

        model.text = "Second version"

        XCTAssertEqual(engine.spokenTexts, ["First version"])
    }

    func testClearStopsAndEmptiesText() {
        let engine = FakeSpeechEngine()
        let model = EditorModel(speechController: SpeechController(engine: engine))
        model.text = "Hello"
        model.performPrimaryAction()

        model.clear()

        XCTAssertEqual(model.text, "")
        XCTAssertEqual(model.speechController.playbackState, .idle)
        XCTAssertEqual(model.statistics, TextStatistics(wordCount: 0, characterCount: 0))
    }
}
