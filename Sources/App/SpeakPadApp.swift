import AppKit
import SwiftUI

@main
@MainActor
struct SpeakPadApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var model = EditorModel()

    var body: some Scene {
        Window("SpeakPad", id: "main") {
            EditorView(model: model)
        }
        .defaultSize(width: 760, height: 540)
        .windowResizability(.contentMinSize)
        .commands {
            SpeakPadCommands(model: model)
        }
    }
}
@MainActor
private final class AppDelegate: NSObject, NSApplicationDelegate {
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

            Button("Clear Text") {
                model.clear()
            }
            .keyboardShortcut("k", modifiers: [.command, .shift])
            .disabled(model.text.isEmpty)
        }
    }
}
