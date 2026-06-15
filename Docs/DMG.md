# DMG Packaging

Simple Teleprompter includes `scripts/create-dmg.sh`, which builds the Release app and packages it into `build/SimpleTeleprompter.dmg`.

```bash
cd SimpleTeleprompter
chmod +x scripts/build.sh scripts/create-dmg.sh
./scripts/create-dmg.sh
```

The DMG contains:

- `Simple Teleprompter.app`
- An `Applications` shortcut for drag-and-drop installation

For private/local use, the app uses ad-hoc signing. For public distribution, sign and notarize the app with an Apple Developer ID certificate before creating the DMG.
