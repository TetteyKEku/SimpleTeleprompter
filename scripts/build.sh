#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT="$ROOT_DIR/SimpleTeleprompter.xcodeproj"
SCHEME="SimpleTeleprompter"
APP_BUNDLE_NAME="Simple Teleprompter"
CONFIGURATION="${CONFIGURATION:-Release}"
DERIVED_DATA="$ROOT_DIR/build/DerivedData"
APP_OUTPUT="$ROOT_DIR/build/$APP_BUNDLE_NAME.app"

if ! xcodebuild -version >/dev/null 2>&1; then
  echo "Full Xcode is not selected. Falling back to the local Swift compiler build."
  "$ROOT_DIR/scripts/build-local.sh"
  exit 0
fi

mkdir -p "$ROOT_DIR/build"

xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -derivedDataPath "$DERIVED_DATA" \
  build

rm -rf "$APP_OUTPUT"
ditto "$DERIVED_DATA/Build/Products/$CONFIGURATION/$APP_BUNDLE_NAME.app" "$APP_OUTPUT"

echo "Built $APP_OUTPUT"
