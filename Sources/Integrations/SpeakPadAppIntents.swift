import AppIntents

public struct SpeakTextIntent: AudioPlaybackIntent {
    public static let title: LocalizedStringResource = "Speak Text"
    public static let description = IntentDescription(
        "Reads the supplied text aloud in SpeakPad."
    )
    public static let openAppWhenRun = true
    @available(macOS 26.0, *)
    public static var supportedModes: IntentModes {
        .foreground(.immediate)
    }

    @Parameter(
        title: "Text",
        description: "The text for SpeakPad to speak on this Mac.",
        inputConnectionBehavior: .connectToPreviousIntentResult
    )
    public var text: String

    public static var parameterSummary: some ParameterSummary {
        Summary("Speak \(\.$text)")
    }

    public init() {}

    public init(text: String) {
        self.text = text
    }

    public func perform() async throws -> some IntentResult & ProvidesDialog {
        let requestedText = text
        guard requestedText.contains(where: { !$0.isWhitespace }) else {
            return .result(dialog: "SpeakPad needs some text to read aloud.")
        }

        await MainActor.run {
            ExternalSpeechRouter.shared.submit(.speak(text: requestedText))
        }
        return .result(dialog: "SpeakPad will read the text aloud.")
    }
}

public struct StopSpeechIntent: AppIntent {
    public static let title: LocalizedStringResource = "Stop Speech"
    public static let description = IntentDescription(
        "Stops SpeakPad from reading aloud."
    )
    public static let openAppWhenRun = true
    @available(macOS 26.0, *)
    public static var supportedModes: IntentModes {
        .foreground(.immediate)
    }

    public init() {}

    public func perform() async throws -> some IntentResult & ProvidesDialog {
        await MainActor.run {
            ExternalSpeechRouter.shared.submit(.stop)
        }
        return .result(dialog: "SpeakPad stopped speaking.")
    }
}
