#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_BUNDLE_NAME="Simple Teleprompter"
DMG_NAME="SimpleTeleprompter"
APP_PATH="$ROOT_DIR/build/$APP_BUNDLE_NAME.app"
DMG_STAGING="$ROOT_DIR/build/dmg-staging"
DMG_PATH="$ROOT_DIR/build/$DMG_NAME.dmg"

"$ROOT_DIR/scripts/build.sh"

if [[ ! -d "$APP_PATH" ]]; then
  echo "Expected app bundle not found at $APP_PATH"
  exit 1
fi

rm -rf "$DMG_STAGING" "$DMG_PATH"
mkdir -p "$DMG_STAGING"

ditto "$APP_PATH" "$DMG_STAGING/$APP_BUNDLE_NAME.app"
ln -s /Applications "$DMG_STAGING/Applications"

hdiutil create \
  -volname "Simple Teleprompter" \
  -srcfolder "$DMG_STAGING" \
  -ov \
  -format UDZO \
  "$DMG_PATH"

echo "Created $DMG_PATH"
