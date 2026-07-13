import AppKit
import SwiftUI

@main
@MainActor
struct SpeakPadApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var model = EditorModel()
    private let externalURLHandler = ExternalSpeechURLHandler()

    var body: some Scene {
        Window("SpeakPad", id: "main") {
            EditorView(model: model)
                .onAppear {
                    ExternalSpeechRouter.shared.installHandler {
                        handleExternalRequest($0)
                    }
                }
                .onOpenURL { url in
                    externalURLHandler.handle(url)
                }
        }
        .defaultSize(width: 980, height: 660)
        .windowResizability(.contentMinSize)
        .commands {
            SpeakPadCommands(model: model)
        }
    }

    private func handleExternalRequest(_ request: ExternalSpeechRequest) {
        switch request {
        case .speak(let text):
            model.speak(text)
        case .pause:
            model.speechController.pause()
        case .resume:
            model.speechController.resume()
        case .stop:
            model.stop()
        }
    }
}

@MainActor
private final class AppDelegate: NSObject, NSApplicationDelegate {
    private let servicesProvider = SpeakPadServicesProvider()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApplication.shared.servicesProvider = servicesProvider
        NSUpdateDynamicServices()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

@MainActor
private struct SpeakPadCommands: Commands {
    let model: EditorModel

    var body: some Commands {
        CommandMenu("Speech") {
            Button(model.primaryCommandTitle) {
                model.performPrimaryAction()
            }
            .keyboardShortcut(.return, modifiers: .command)
            .disabled(!model.canPerformPrimaryAction)

            Button("Stop Speech") {
                model.stop()
            }
            .keyboardShortcut(".", modifiers: .command)
            .disabled(model.speechController.playbackState == .idle)

            Divider()

            Button("Paste and Speak") {
                model.pasteAndSpeak()
            }
            .keyboardShortcut("v", modifiers: [.command, .shift])

            Button("Clear Text") {
                model.clear()
            }
            .keyboardShortcut("k", modifiers: [.command, .shift])
            .disabled(model.text.isEmpty)
        }
    }
}
