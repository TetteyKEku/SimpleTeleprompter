#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_BUNDLE_NAME="Simple Teleprompter"
EXECUTABLE_NAME="SimpleTeleprompter"
BUILD_DIR="$ROOT_DIR/build"
APP_BUNDLE="$BUILD_DIR/$APP_BUNDLE_NAME.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
MODULE_CACHE_DIR="$BUILD_DIR/ModuleCache"
SDK_PATH="$(xcrun --sdk macosx --show-sdk-path)"
ARCH="$(uname -m)"

SOURCES=(
  "$ROOT_DIR/SimpleTeleprompter/Models/AppPreferences.swift"
  "$ROOT_DIR/SimpleTeleprompter/Models/SampleScript.swift"
  "$ROOT_DIR/SimpleTeleprompter/Models/TeleprompterController.swift"
  "$ROOT_DIR/SimpleTeleprompter/Services/CameraManager.swift"
  "$ROOT_DIR/SimpleTeleprompter/Views/CameraPreviewView.swift"
  "$ROOT_DIR/SimpleTeleprompter/Views/LightPanelView.swift"
  "$ROOT_DIR/SimpleTeleprompter/Views/TeleprompterView.swift"
  "$ROOT_DIR/SimpleTeleprompter/Views/SettingsView.swift"
  "$ROOT_DIR/SimpleTeleprompter/Views/ScriptEditorView.swift"
  "$ROOT_DIR/SimpleTeleprompter/Views/ContentView.swift"
  "$ROOT_DIR/SimpleTeleprompter/SimpleTeleprompterApp.swift"
)

rm -rf "$APP_BUNDLE"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR" "$MODULE_CACHE_DIR"
cp "$ROOT_DIR/Support/Info.plist" "$CONTENTS_DIR/Info.plist"
cp "$ROOT_DIR/Support/SimpleTeleprompter.icns" "$RESOURCES_DIR/SimpleTeleprompter.icns"

CLANG_MODULE_CACHE_PATH="$MODULE_CACHE_DIR" \
SDKROOT="$SDK_PATH" \
swiftc \
  -sdk "$SDK_PATH" \
  -target "$ARCH-apple-macos13.0" \
  -O \
  -framework AppKit \
  -framework AVFoundation \
  -framework SwiftUI \
  -framework UniformTypeIdentifiers \
  "${SOURCES[@]}" \
  -o "$MACOS_DIR/$EXECUTABLE_NAME"

codesign --force --sign - \
  --entitlements "$ROOT_DIR/SimpleTeleprompter/SimpleTeleprompter.entitlements" \
  "$APP_BUNDLE"

echo "Built $APP_BUNDLE"
