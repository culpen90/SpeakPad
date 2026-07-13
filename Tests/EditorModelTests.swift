import Foundation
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

    func testPrimaryActionUsesCurrentSpeechConfiguration() {
        let engine = FakeSpeechEngine()
        let model = EditorModel(
            speechController: SpeechController(engine: engine),
            installedVoices: [],
            preferences: isolatedPreferences()
        )
        model.text = "Read this"
        model.rate = 0.3
        model.pitch = 1.25
        model.volume = 0.8

        model.performPrimaryAction()

        XCTAssertEqual(
            engine.configurations,
            [SpeechConfiguration(rate: 0.3, pitch: 1.25, volume: 0.8)]
        )
    }

    func testPasteAndSpeakReplacesTextAndStartsSpeech() {
        let engine = FakeSpeechEngine()
        let model = EditorModel(
            speechController: SpeechController(engine: engine),
            installedVoices: [],
            preferences: isolatedPreferences(),
            clipboardReader: { "From the clipboard" }
        )

        XCTAssertTrue(model.pasteAndSpeak())

        XCTAssertEqual(model.text, "From the clipboard")
        XCTAssertEqual(engine.spokenTexts, ["From the clipboard"])
    }

    func testPasteAndSpeakExplainsWhenClipboardHasNoText() {
        let engine = FakeSpeechEngine()
        let model = EditorModel(
            speechController: SpeechController(engine: engine),
            installedVoices: [],
            preferences: isolatedPreferences(),
            clipboardReader: { "  \n" }
        )

        XCTAssertFalse(model.pasteAndSpeak())

        XCTAssertEqual(model.noticeMessage, "The clipboard doesn’t contain any text.")
        XCTAssertTrue(engine.spokenTexts.isEmpty)
    }

    func testSpeakLoadsExternalTextAndUsesSettings() {
        let engine = FakeSpeechEngine()
        let model = EditorModel(
            speechController: SpeechController(engine: engine),
            installedVoices: [],
            preferences: isolatedPreferences()
        )
        model.rate = 0.4

        model.speak("Sent from another app")

        XCTAssertEqual(model.text, "Sent from another app")
        XCTAssertEqual(engine.spokenTexts, ["Sent from another app"])
        XCTAssertEqual(engine.configurations.first?.rate, 0.4)
    }

    func testSpeechSettingsPersistForTheNextModel() {
        let preferences = isolatedPreferences()
        let firstModel = EditorModel(
            speechController: SpeechController(engine: FakeSpeechEngine()),
            installedVoices: [],
            preferences: preferences
        )
        firstModel.rate = 0.35
        firstModel.pitch = 1.4
        firstModel.volume = 0.65

        let restoredModel = EditorModel(
            speechController: SpeechController(engine: FakeSpeechEngine()),
            installedVoices: [],
            preferences: preferences
        )

        XCTAssertEqual(restoredModel.rate, 0.35)
        XCTAssertEqual(restoredModel.pitch, 1.4)
        XCTAssertEqual(restoredModel.volume, 0.65)
    }

    private func isolatedPreferences() -> UserDefaults {
        let suiteName = "EditorModelTests.\(UUID().uuidString)"
        return UserDefaults(suiteName: suiteName)!
    }
}
