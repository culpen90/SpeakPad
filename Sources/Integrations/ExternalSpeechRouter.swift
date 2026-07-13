import Foundation

/// Delivers external speech requests to the app while preserving requests that
/// arrive before SpeakPad's speech model is ready.
@MainActor
public final class ExternalSpeechRouter {
    public typealias Handler = @MainActor (ExternalSpeechRequest) -> Void

    public static let shared = ExternalSpeechRouter()

    private var handler: Handler?
    private var queuedRequests: [ExternalSpeechRequest] = []
    private var isDraining = false

    public init() {}

    public var pendingRequestCount: Int {
        queuedRequests.count
    }

    /// Installs or replaces the destination and immediately delivers any
    /// buffered requests in first-in, first-out order.
    public func installHandler(_ handler: @escaping Handler) {
        self.handler = handler
        drainIfPossible()
    }

    /// Removes the destination. Requests submitted afterward are buffered until
    /// another handler is installed.
    public func removeHandler() {
        handler = nil
    }

    public func submit(_ request: ExternalSpeechRequest) {
        queuedRequests.append(request)
        drainIfPossible()
    }

    private func drainIfPossible() {
        guard !isDraining, handler != nil else {
            return
        }

        isDraining = true
        defer { isDraining = false }

        while !queuedRequests.isEmpty, let handler {
            let request = queuedRequests.removeFirst()
            handler(request)
        }
    }
}
