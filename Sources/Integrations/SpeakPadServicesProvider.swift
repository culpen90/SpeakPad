import AppKit

/// The Objective-C-compatible endpoint advertised through the `NSServices`
/// entry in SpeakPad's Info.plist.
@MainActor
public final class SpeakPadServicesProvider: NSObject {
    private let router: ExternalSpeechRouter

    public init(router: ExternalSpeechRouter) {
        self.router = router
        super.init()
    }

    public override convenience init() {
        self.init(router: .shared)
    }

    @objc(speakText:userData:error:)
    public func speakText(
        _ pasteboard: NSPasteboard,
        userData: String?,
        error: AutoreleasingUnsafeMutablePointer<NSString?>
    ) {
        guard let text = PasteboardTextReader.readText(from: pasteboard),
              text.contains(where: { !$0.isWhitespace }) else {
            error.pointee = "SpeakPad did not receive any text to speak."
            return
        }

        router.submit(.speak(text: text))
    }
}
