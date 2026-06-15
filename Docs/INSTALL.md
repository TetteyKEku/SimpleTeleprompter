# Install Simple Teleprompter on macOS

This guide is for installing the local DMG build on your Mac.

## 1. Build the app and DMG

From Terminal:

```bash
cd /Users/ekutettey/Downloads/whatsapp_sales_order_mvp/PromptLightStudio
./scripts/create-dmg.sh
```

The installer will be created here:

```text
/Users/ekutettey/Downloads/whatsapp_sales_order_mvp/PromptLightStudio/build/SimpleTeleprompter.dmg
```

## 2. Open the DMG

Double-click:

```text
SimpleTeleprompter.dmg
```

Then drag **Simple Teleprompter.app** into **Applications**.

## 3. Open the app

Go to **Applications** and open **Simple Teleprompter**.

Because this is a local ad-hoc signed app, macOS may show a security warning. If that happens:

1. Open **System Settings**.
2. Go to **Privacy & Security**.
3. Scroll to the security message for Simple Teleprompter.
4. Click **Open Anyway**.
5. Confirm that you want to open the app.

## 4. Allow camera and microphone

The first time you run the app, macOS should ask for camera and microphone access. Click **Allow** for both.

If you accidentally deny access:

1. Open **System Settings**.
2. Go to **Privacy & Security**.
3. Open **Camera** and enable **Simple Teleprompter**.
4. Open **Microphone** and enable **Simple Teleprompter**.
5. Quit and reopen the app.

## 5. Use the eye-contact guide

For better eye contact, turn on **Eye contact guide** in the Prompter settings and move **Eye line** closer to the top of the video. Put the app window as close to your physical camera as possible, then read near the small camera guide marker.

The guide is only visible in the app preview. It is not burned into the saved recording.

## 6. Run without installing

You can also run the app directly from the project:

```bash
cd /Users/ekutettey/Downloads/whatsapp_sales_order_mvp/PromptLightStudio
./scripts/run-local.sh
```
