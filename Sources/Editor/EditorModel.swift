import AppKit
import Foundation
import Observation

@MainActor
@Observable
final class EditorModel {
    private enum PreferenceKey {
        static let voiceIdentifier = "speech.voiceIdentifier"
        static let rate = "speech.rate"
        static let pitch = "speech.pitch"
        static let volume = "speech.volume"
    }

    var text = "" {
        didSet {
            guard text != oldValue else {
                return
            }

            noticeMessage = nil
            speechController.dismissError()
        }
    }

    var selectedVoiceIdentifier: String? {
        didSet {
            guard selectedVoiceIdentifier != oldValue else {
                return
            }

            persistVoiceIdentifier()
        }
    }

    var rate: Float {
        didSet {
            guard rate != oldValue else {
                return
            }

            preferences.set(rate, forKey: PreferenceKey.rate)
        }
    }

    var pitch: Float {
        didSet {
            guard pitch != oldValue else {
                return
            }

            preferences.set(pitch, forKey: PreferenceKey.pitch)
        }
    }

    var volume: Float {
        didSet {
            guard volume != oldValue else {
                return
            }

            preferences.set(volume, forKey: PreferenceKey.volume)
        }
    }

    private(set) var noticeMessage: String?

    let speechController: SpeechController
    let installedVoices: [SpeechVoice]

    @ObservationIgnored private let preferences: UserDefaults
    @ObservationIgnored private let clipboardReader: () -> String?

    init(
        speechController: SpeechController? = nil,
        installedVoices: [SpeechVoice]? = nil,
        preferences: UserDefaults = .standard,
        clipboardReader: (() -> String?)? = nil
    ) {
        let voices = installedVoices ?? SpeechVoiceCatalog.installedVoices()
        let storedVoiceIdentifier = preferences.string(
            forKey: PreferenceKey.voiceIdentifier
        )
        let storedConfiguration = SpeechConfiguration(
            voiceIdentifier: storedVoiceIdentifier,
            rate: Self.floatValue(
                in: preferences,
                forKey: PreferenceKey.rate,
                fallback: SpeechConfiguration.defaultRate
            ),
            pitch: Self.floatValue(
                in: preferences,
                forKey: PreferenceKey.pitch,
                fallback: SpeechConfiguration.defaultPitch
            ),
            volume: Self.floatValue(
                in: preferences,
                forKey: PreferenceKey.volume,
                fallback: SpeechConfiguration.defaultVolume
            )
        )

        self.speechController = speechController ?? SpeechController()
        self.installedVoices = voices
        self.preferences = preferences
        self.clipboardReader = clipboardReader ?? {
            NSPasteboard.general.string(forType: .string)
        }
        selectedVoiceIdentifier = voices.contains {
            $0.identifier == storedConfiguration.voiceIdentifier
        } ? storedConfiguration.voiceIdentifier : nil
        rate = storedConfiguration.rate
        pitch = storedConfiguration.pitch
        volume = storedConfiguration.volume

        if storedVoiceIdentifier != nil, selectedVoiceIdentifier == nil {
            preferences.removeObject(forKey: PreferenceKey.voiceIdentifier)
        }
    }

    var statistics: TextStatistics {
        TextStatistics(text: text)
    }

    var hasReadableText: Bool {
        text.contains(where: { !$0.isWhitespace })
    }

    var canPerformPrimaryAction: Bool {
        speechController.playbackState != .idle || hasReadableText
    }

    var primaryButtonTitle: String {
        switch speechController.playbackState {
        case .idle:
            "Speak"
        case .speaking:
            "Pause"
        case .paused:
            "Resume"
        }
    }

    var primaryButtonSymbol: String {
        switch speechController.playbackState {
        case .idle:
            "speaker.wave.2.fill"
        case .speaking:
            "pause.fill"
        case .paused:
            "play.fill"
        }
    }

    var primaryCommandTitle: String {
        switch speechController.playbackState {
        case .idle:
            "Speak Text"
        case .speaking:
            "Pause Speech"
        case .paused:
            "Resume Speech"
        }
    }

    var speechConfiguration: SpeechConfiguration {
        SpeechConfiguration(
            voiceIdentifier: selectedVoiceIdentifier,
            rate: rate,
            pitch: pitch,
            volume: volume
        )
    }

    var selectedVoice: SpeechVoice? {
        guard let selectedVoiceIdentifier else {
            return nil
        }

        return installedVoices.first { $0.identifier == selectedVoiceIdentifier }
    }

    var voiceDescription: String {
        guard let selectedVoice else {
            return "System default"
        }

        return "\(selectedVoice.name), \(selectedVoice.languageName)"
    }

    var rateDescription: String {
        let difference = rate - SpeechConfiguration.defaultRate

        if abs(difference) < 0.02 {
            return "Default"
        }
        if difference < -0.2 {
            return "Very slow"
        }
        if difference < 0 {
            return "Slower"
        }
        if difference > 0.2 {
            return "Very fast"
        }
        return "Faster"
    }

    var pitchDescription: String {
        String(format: "%.2f×", pitch)
    }

    var volumePercentage: Int {
        Int((volume * 100).rounded())
    }

    func performPrimaryAction() {
        switch speechController.playbackState {
        case .idle:
            speechController.read(text, configuration: speechConfiguration)
        case .speaking:
            speechController.pause()
        case .paused:
            speechController.resume()
        }
    }

    func speak(_ incomingText: String) {
        guard incomingText.contains(where: { !$0.isWhitespace }) else {
            noticeMessage = "There isn’t any text to speak."
            return
        }

        text = incomingText
        speechController.read(incomingText, configuration: speechConfiguration)
    }

    @discardableResult
    func pasteAndSpeak() -> Bool {
        guard let clipboardText = clipboardReader(),
              clipboardText.contains(where: { !$0.isWhitespace })
        else {
            noticeMessage = "The clipboard doesn’t contain any text."
            return false
        }

        speak(clipboardText)
        return true
    }

    func previewVoice() {
        let voiceName = selectedVoice?.name ?? "your system voice"
        speechController.read(
            "Hello from SpeakPad. This is \(voiceName).",
            configuration: speechConfiguration
        )
    }

    func stop() {
        speechController.stop()
    }

    func clear() {
        guard !text.isEmpty else {
            return
        }

        speechController.stop()
        text = ""
    }

    func resetSpeechSettings() {
        selectedVoiceIdentifier = nil
        rate = SpeechConfiguration.defaultRate
        pitch = SpeechConfiguration.defaultPitch
        volume = SpeechConfiguration.defaultVolume
    }

    func dismissNotice() {
        noticeMessage = nil
    }

    private func persistVoiceIdentifier() {
        if let selectedVoiceIdentifier {
            preferences.set(
                selectedVoiceIdentifier,
                forKey: PreferenceKey.voiceIdentifier
            )
        } else {
            preferences.removeObject(forKey: PreferenceKey.voiceIdentifier)
        }
    }

    private static func floatValue(
        in defaults: UserDefaults,
        forKey key: String,
        fallback: Float
    ) -> Float {
        guard let number = defaults.object(forKey: key) as? NSNumber else {
            return fallback
        }

        return number.floatValue
    }
}
