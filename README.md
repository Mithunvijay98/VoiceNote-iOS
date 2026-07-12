# Voice Notes

A SwiftUI iOS app for recording, visualizing, and playing back voice recordings — built as a hiring challenge submission.

## Features

- **Record with live waveform** — tap the record button to start recording. A real-time waveform renders from live audio metering, with bars colored like a VU meter (green → amber → red) based on loudness.
- **Recordings list** — every saved recording shows its title, duration, and date/time, styled as cards.
- **Playback with draggable waveform seeking** — tap any recording to open a playback sheet showing the actual waveform of that file. Drag anywhere on the waveform to scrub to that point; play/pause with the center button.
- **Rename** — swipe a recording left-to-right to rename it.
- **Delete** — swipe right-to-left to delete a recording (also removes the underlying audio file from disk).
- **Background recording** — recording continues if the app is backgrounded (e.g. screen lock, switching apps).
- **Interruption handling** — an incoming call or other audio interruption cleanly pauses live metering rather than leaving the UI in a broken state; recording is not silently auto-resumed afterward, to avoid splicing unrelated audio together without the user's awareness.
- **Haptics & motion** — impact/notification haptics on record, save, delete, rename, and play/pause; animated list insert/remove; a pulsing "sound propagating" animation on the record button while recording.

## Tech stack

- **SwiftUI** (iOS 17+), MVVM
- **SwiftData** for persisting recording metadata (title, file reference, duration, date)
- **AVAudioRecorder** with metering enabled for recording + live waveform data
- **AVAudioPlayer** for playback
- **AVAudioFile** for reading back real waveform data from saved files and for computing ground-truth recording duration
- **Canvas** (SwiftUI) for waveform rendering

## Setup instructions

1. Clone the repo and open `VoiceNotes.xcodeproj` in Xcode (15.0+, iOS 17+ deployment target).
2. Select your development team under **Signing & Capabilities** if running on a physical device (required for microphone access on-device).
3. Build and run on a simulator or device (**⌘R**). Note: the iOS Simulator has no real microphone input, so live waveform bars will stay flat when run there — for a meaningful test of recording/waveform behavior, run on a physical device.
4. On first launch, grant microphone access when prompted.

No third-party dependencies or package installs are required — everything is built on native SwiftUI/AVFoundation/SwiftData.
