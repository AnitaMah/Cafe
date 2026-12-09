# Manual QA protocol — Clay Bento

## Small-screen check (iPhone SE, 375×667)

- Simulator: `flutter emulators --launch apple_ios_simulator` then pick "iPhone SE (3rd generation)" in Xcode's Simulator app, or in Android Studio's AVD Manager create/launch a device with resolution set to 375×667 (density 2x).
- DevTools: with the app running, open Flutter DevTools → "Flutter Inspector" → use the device toolbar to set a custom size to 375×667 if no SE profile is available.
- Check: bento grid tiles don't overflow or clip text; bottom sheet (item detail) doesn't get cut off above the keyboard/safe area; cart subtotal row stays visible without scrolling on the smallest cart (1 item).

## Theme check (light / dark)

- iOS Simulator: Settings → Developer → Dark Appearance toggle, or `xcrun simctl ui booted appearance dark|light`.
- Android Emulator: Settings → Display → Dark theme toggle, or `adb shell "cmd uimode night yes|no"`.
- Check each of the 5 screens against `docs/design-checklist.md` in both modes — cocoa bg, coral/mint accents, and category colors must stay legible in both.

## Pre-merge checklist (feature/clay-bento-app → main)

- [ ] All 5 role PRs merged into `feature/clay-bento-app` (#1 B1, #2 B2, #3 F1, #4 F2, #5 F3)
- [ ] CI green on `feature/clay-bento-app` (flutter analyze + flutter test)
- [ ] `docs/design-checklist.md` fully checked off
- [ ] Integration test (`app/integration_test/main_flow_test.dart`) passes against the merged branch
- [ ] Manual small-screen and light/dark pass done on the merged branch, not just individual PRs
- [ ] No hardcoded café name/branding left in `app/lib`
