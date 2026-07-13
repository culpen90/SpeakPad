import AppKit
import Observation
import SwiftUI

struct EditorView: View {
    @Bindable var model: EditorModel
    @FocusState private var editorIsFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header
            editor
            footer
        }
        .padding(24)
        .frame(
            minWidth: 620,
            idealWidth: 760,
            minHeight: 440,
            idealHeight: 540
        )
        .background {
            LinearGradient(
                colors: [
                    Color(nsColor: .windowBackgroundColor),
                    Color.accentColor.opacity(0.035)
                ],
                startPoint: .top,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
        .onAppear {
            DispatchQueue.main.async {
                editorIsFocused = true
            }
        }
        .onDisappear {
            model.stop()
        }
    }

    private var header: some View {
        HStack(spacing: 13) {
            Image(systemName: "text.bubble.fill")
                .font(.system(size: 30, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.tint)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("SpeakPad")
                    .font(.title2.weight(.semibold))
                Text("Type or paste anything, then hear it in your Mac’s system voice.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text("Text to speak")
                    .font(.headline)
                Spacer()
                Text("⌘↩ to read")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color(nsColor: .textBackgroundColor))

                TextEditor(text: $model.text)
                    .font(.system(size: 16))
                    .textEditorStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .padding(10)
                    .focused($editorIsFocused)
                    .accessibilityLabel("Text to speak")
                    .accessibilityHint("Enter or paste the text you want your Mac to read aloud.")

                if model.text.isEmpty {
                    Text("Type or paste text to hear it spoken…")
                        .font(.system(size: 16))
                        .foregroundStyle(.tertiary)
                        .padding(.horizontal, 15)
                        .padding(.vertical, 16)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(
                        editorIsFocused ? Color.accentColor : Color.primary.opacity(0.12),
                        lineWidth: editorIsFocused ? 2 : 1
                    )
            }
            .frame(minHeight: 270)
        }
    }

    private var footer: some View {
        VStack(spacing: 14) {
            Divider()

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 5) {
                    SpeechStatusView(
                        state: model.speechController.playbackState,
                        errorMessage: model.speechController.errorMessage
                    )

                    Text(model.statistics.summary)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel(model.statistics.summary)
                }

                Spacer(minLength: 12)

                HStack(spacing: 9) {
                    Button {
                        model.clear()
                        editorIsFocused = true
                    } label: {
                        Label("Clear", systemImage: "xmark")
                    }
                    .controlSize(.large)
                    .disabled(model.text.isEmpty)
                    .help("Clear text (⇧⌘K)")
                    .accessibilityHint("Stops speech and removes all text.")

                    Button {
                        model.stop()
                    } label: {
                        Label("Stop", systemImage: "stop.fill")
                    }
                    .controlSize(.large)
                    .disabled(model.speechController.playbackState == .idle)
                    .help("Stop speech (⌘.)")
                    .accessibilityHint("Stops reading and returns to the beginning.")

                    Button {
                        model.performPrimaryAction()
                    } label: {
                        Label(model.primaryButtonTitle, systemImage: model.primaryButtonSymbol)
                            .frame(minWidth: 78)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(!model.canPerformPrimaryAction)
                    .help("\(model.primaryCommandTitle) (⌘↩)")
                    .accessibilityHint(primaryAccessibilityHint)
                }
            }
        }
    }

    private var primaryAccessibilityHint: String {
        switch model.speechController.playbackState {
        case .idle:
            "Reads the current text from the beginning."
        case .speaking:
            "Pauses the current reading."
        case .paused:
            "Continues the current reading."
        }
    }
}

private struct SpeechStatusView: View {
    let state: PlaybackState
    let errorMessage: String?

    var body: some View {
        HStack(spacing: 7) {
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
                .accessibilityHidden(true)

            Text(errorMessage ?? state.statusText)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(errorMessage == nil ? Color.primary : Color.red)
                .lineLimit(1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Speech status: \(errorMessage ?? state.statusText)")
    }

    private var statusColor: Color {
        if errorMessage != nil {
            return .red
        }

        switch state {
        case .idle:
            return .secondary
        case .speaking:
            return .green
        case .paused:
            return .orange
        }
    }
}

#Preview {
    EditorView(model: EditorModel())
}
