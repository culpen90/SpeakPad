import AppKit
import Foundation

public enum ExternalSpeechURLAction: Equatable, Sendable {
    case request(ExternalSpeechRequest)
    case speakClipboard
}

public enum ExternalSpeechURLParseError: Error, Equatable, Sendable {
    case unsupportedScheme
    case missingAction
    case unsupportedAction(String)
    case unexpectedAuthority
    case unexpectedPath
    case unexpectedFragment
    case unexpectedQuery
    case duplicateText
    case missingText
    case textTooLong
}

/// Parses the deliberately small `speakpad://` URL surface without executing
/// any request.
public struct ExternalSpeechURLParser: Sendable {
    public static let maximumSpeakTextUTF8ByteCount = 100_000

    public init() {}

    public func parse(_ url: URL) throws -> ExternalSpeechURLAction {
        guard let components = URLComponents(
            url: url,
            resolvingAgainstBaseURL: false
        ) else {
            throw ExternalSpeechURLParseError.unsupportedScheme
        }

        guard components.scheme?.lowercased() == "speakpad" else {
            throw ExternalSpeechURLParseError.unsupportedScheme
        }
        guard components.user == nil,
              components.password == nil,
              components.port == nil else {
            throw ExternalSpeechURLParseError.unexpectedAuthority
        }
        guard components.path.isEmpty || components.path == "/" else {
            throw ExternalSpeechURLParseError.unexpectedPath
        }
        guard components.fragment == nil else {
            throw ExternalSpeechURLParseError.unexpectedFragment
        }
        guard let rawAction = components.host, !rawAction.isEmpty else {
            throw ExternalSpeechURLParseError.missingAction
        }

        let action = rawAction.lowercased()
        switch action {
        case "speak":
            return try parseSpeakAction(components.queryItems ?? [])
        case "pause":
            try requireNoQuery(components.queryItems)
            return .request(.pause)
        case "resume":
            try requireNoQuery(components.queryItems)
            return .request(.resume)
        case "stop":
            try requireNoQuery(components.queryItems)
            return .request(.stop)
        case "clipboard":
            try requireNoQuery(components.queryItems)
            return .speakClipboard
        default:
            throw ExternalSpeechURLParseError.unsupportedAction(action)
        }
    }

    private func parseSpeakAction(
        _ queryItems: [URLQueryItem]
    ) throws -> ExternalSpeechURLAction {
        guard queryItems.allSatisfy({ $0.name == "text" }) else {
            throw ExternalSpeechURLParseError.unexpectedQuery
        }

        let textItems = queryItems.filter { $0.name == "text" }
        guard textItems.count <= 1 else {
            throw ExternalSpeechURLParseError.duplicateText
        }
        guard let text = textItems.first?.value,
              text.contains(where: { !$0.isWhitespace }) else {
            throw ExternalSpeechURLParseError.missingText
        }
        guard text.utf8.count <= Self.maximumSpeakTextUTF8ByteCount else {
            throw ExternalSpeechURLParseError.textTooLong
        }

        return .request(.speak(text: text))
    }

    private func requireNoQuery(_ queryItems: [URLQueryItem]?) throws {
        guard queryItems?.isEmpty ?? true else {
            throw ExternalSpeechURLParseError.unexpectedQuery
        }
    }
}

@MainActor
public protocol ExternalSpeechClipboardReading: AnyObject {
    func readText() -> String?
}

@MainActor
public final class SystemExternalSpeechClipboardReader: ExternalSpeechClipboardReading {
    private let pasteboard: NSPasteboard

    public init(pasteboard: NSPasteboard) {
        self.pasteboard = pasteboard
    }

    public convenience init() {
        self.init(pasteboard: .general)
    }

    public func readText() -> String? {
        PasteboardTextReader.readText(from: pasteboard)
    }
}

/// Resolves URL-only concerns such as clipboard access and submits the resulting
/// transport-independent request to the router.
@MainActor
public final class ExternalSpeechURLHandler {
    private let parser: ExternalSpeechURLParser
    private let router: ExternalSpeechRouter
    private let clipboard: any ExternalSpeechClipboardReading

    public init(
        parser: ExternalSpeechURLParser,
        router: ExternalSpeechRouter,
        clipboard: any ExternalSpeechClipboardReading
    ) {
        self.parser = parser
        self.router = router
        self.clipboard = clipboard
    }

    public convenience init() {
        self.init(
            parser: ExternalSpeechURLParser(),
            router: .shared,
            clipboard: SystemExternalSpeechClipboardReader()
        )
    }

    @discardableResult
    public func handle(_ url: URL) -> Bool {
        guard let action = try? parser.parse(url) else {
            return false
        }

        switch action {
        case .request(let request):
            router.submit(request)
            return true
        case .speakClipboard:
            guard let text = clipboard.readText(),
                  text.contains(where: { !$0.isWhitespace }) else {
                return false
            }
            router.submit(.speak(text: text))
            return true
        }
    }
}

enum PasteboardTextReader {
    static func readText(from pasteboard: NSPasteboard) -> String? {
        // `.string` is AppKit's typed name for `public.utf8-plain-text`.
        pasteboard.string(forType: .string)
            ?? pasteboard.string(
                forType: NSPasteboard.PasteboardType("NSStringPboardType")
            )
    }
}
