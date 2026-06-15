# Simple Teleprompter

Simple Teleprompter is a native macOS teleprompter app for recording camera videos while reading a scrolling script. The script appears over the live preview only; the exported `.mov` contains the camera and microphone recording without burned-in teleprompter text.

## Features

- SwiftUI macOS interface with light, dark, and system appearance modes
- Large script editor with clear, sample, font size, alignment, and `.txt` export controls
- Smooth preview-only teleprompter overlay with start, pause, reset, speed, font size, and mirror controls
- AVFoundation camera preview and `.mov` recording with microphone audio
- Horizontal 16:9 and vertical 9:16 recording modes
- Eye-contact guide and adjustable eye line so the script can sit closer to the camera
- 3-second countdown, recording timer, and keyboard shortcuts
- Soft screen light panel with adjustable intensity
- Save panel after recording with filenames like `SimpleTeleprompter_Horizontal_Recording_YYYY-MM-DD_HH-MM.mov`
- Camera, microphone, no-device, empty-script, and save-failure handling
- DMG build script for local distribution

## Screenshots

Add screenshots here after your first local run:

- Main recording workspace
- Dark mode
- DMG installer window

## Requirements

- macOS 13 Ventura or newer
- Full Xcode installation, not only Command Line Tools
- Camera and microphone access

## Install

See [Docs/INSTALL.md](Docs/INSTALL.md) for a step-by-step Mac install guide.

If `xcodebuild` says the active developer directory is Command Line Tools, run:

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

## Open In Xcode

```bash
cd SimpleTeleprompter
open SimpleTeleprompter.xcodeproj
```

## Run Without Xcode

If Xcode is not working on your Mac, use the local Swift compiler path:

```bash
cd SimpleTeleprompter
chmod +x scripts/build-local.sh scripts/run-local.sh
./scripts/run-local.sh
```

This creates and opens:

```text
build/Simple Teleprompter.app
```

## Build

```bash
cd SimpleTeleprompter
xcodebuild -scheme SimpleTeleprompter -configuration Release
```

Or use the build helper, which places the app at `build/Simple Teleprompter.app`:

```bash
cd SimpleTeleprompter
chmod +x scripts/build.sh
./scripts/build.sh
```

## Create DMG

```bash
cd SimpleTeleprompter
chmod +x scripts/create-dmg.sh
./scripts/create-dmg.sh
```

The DMG will be written to:

```text
build/SimpleTeleprompter.dmg
```

## GitHub Setup

This local repo is not on GitHub until you add a remote and push it. See [Docs/GITHUB.md](Docs/GITHUB.md) for a step-by-step guide.

Create an empty GitHub repository named `SimpleTeleprompter`, then run:

```bash
cd SimpleTeleprompter
git init
git add .
git commit -m "Initial commit: Simple Teleprompter macOS app"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/SimpleTeleprompter.git
git push -u origin main
```

Replace `YOUR_USERNAME` with your GitHub username or organization.

## Keyboard Shortcuts

- `Esc`: stop recording or scrolling

Recording, scrolling, and light controls are handled with the visible buttons so typing in the script editor stays reliable.

## Project Structure

```text
SimpleTeleprompter/
  SimpleTeleprompter.xcodeproj/
  SimpleTeleprompter/
    Models/
    Services/
    Views/
    Assets.xcassets/
  Docs/
  scripts/
```

Important files:

- `Services/CameraManager.swift`: AVFoundation permissions, preview session, recording, save panel
- `Views/TeleprompterView.swift`: smooth scrolling preview overlay
- `Views/ScriptEditorView.swift`: script editing and text export
- `Views/LightPanelView.swift`: adjustable soft screen light
- `Views/ContentView.swift`: app layout and command wiring

## Known Limitations

- The included build settings use local/ad-hoc signing so the app can build without a Developer Team ID.
- Public distribution requires Developer ID signing and Apple notarization.
- The app exports QuickTime `.mov` recordings through `AVCaptureMovieFileOutput`.

## Roadmap

- Add signed and notarized release workflow
- Add MP4 transcoding option
- Add multi-script library
- Add full-screen presenter mode
- Add external display teleprompter mode
- Add waveform or audio level monitoring
