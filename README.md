# SpeakPad

SpeakPad is a native macOS scratchpad for reading any text aloud. Type or paste
text, then use the large Read button to hear it in your Mac’s system voice.

## Features

- Read, pause, resume, and stop without sending text to a server.
- Native multiline editing with standard undo, copy, paste, and spellcheck.
- Live word and character counts.
- Uses the system/default voice and honors assistive-technology speech settings
  when they are active.
- Protects new readings from late completion events from older speech.

## Requirements

- macOS 14 or later
- Xcode 26 or another Xcode version with Swift 6 support
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) to regenerate the project
  (`brew install xcodegen`)

The generated `SpeakPad.xcodeproj` is checked in, so XcodeGen is only required
after changing `project.yml`.

## Build and run

```bash
make run
```

To install a release build in `~/Applications`:

```bash
make install
```

Run the unit tests with:

```bash
make test
```

## Keyboard shortcuts

| Shortcut | Action |
| --- | --- |
| Command-Return | Read, pause, or resume |
| Command-. | Stop |
| Command-Shift-K | Clear text |

SpeakPad uses Apple’s on-device `AVSpeechSynthesizer`. Apple’s Accessibility
feature formerly called Spoken Content is named Read & Speak on newer macOS
versions; its normal selection shortcut can still be used on text selected in
SpeakPad’s native editor.
