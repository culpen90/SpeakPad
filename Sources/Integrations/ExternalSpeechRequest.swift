import Foundation

/// A small, transport-independent command that an external macOS integration
/// can hand to SpeakPad.
public enum ExternalSpeechRequest: Equatable, Sendable {
    case speak(text: String)
    case pause
    case resume
    case stop
}
