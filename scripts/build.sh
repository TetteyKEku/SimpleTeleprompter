#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT="$ROOT_DIR/PromptLightStudio.xcodeproj"
SCHEME="PromptLightStudio"
CONFIGURATION="${CONFIGURATION:-Release}"
DERIVED_DATA="$ROOT_DIR/build/DerivedData"
APP_OUTPUT="$ROOT_DIR/build/$SCHEME.app"

if ! xcodebuild -version >/dev/null 2>&1; then
  echo "Full Xcode is required. Install Xcode from the App Store, then run:"
  echo "  sudo xcode-select -s /Applications/Xcode.app/Contents/Developer"
  exit 1
fi

mkdir -p "$ROOT_DIR/build"

xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -derivedDataPath "$DERIVED_DATA" \
  build

rm -rf "$APP_OUTPUT"
ditto "$DERIVED_DATA/Build/Products/$CONFIGURATION/$SCHEME.app" "$APP_OUTPUT"

echo "Built $APP_OUTPUT"
