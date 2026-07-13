import Observation

@MainActor
@Observable
final class EditorModel {
    var text = "" {
        didSet {
            if text != oldValue {
                speechController.dismissError()
            }
        }
    }

    let speechController: SpeechController

    init(speechController: SpeechController? = nil) {
        self.speechController = speechController ?? SpeechController()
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
            "Read"
        case .speaking:
            "Pause"
        case .paused:
            "Resume"
        }
    }

    var primaryButtonSymbol: String {
        switch speechController.playbackState {
        case .idle:
            "play.fill"
        case .speaking:
            "pause.fill"
        case .paused:
            "play.fill"
        }
    }

    var primaryCommandTitle: String {
        switch speechController.playbackState {
        case .idle:
            "Read Aloud"
        case .speaking:
            "Pause Speech"
        case .paused:
            "Resume Speech"
        }
    }

    func performPrimaryAction() {
        switch speechController.playbackState {
        case .idle:
            speechController.read(text)
        case .speaking:
            speechController.pause()
        case .paused:
            speechController.resume()
        }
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
}
