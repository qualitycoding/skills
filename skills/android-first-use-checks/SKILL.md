---
name: android-first-use-checks
description: Use when writing or reviewing an Android app (Kotlin, Compose, Retrofit, Keystore or encrypted preferences, coroutines, manifest) before calling a screen or the network layer done.
---

# Android first-use checks

Five defects shipped with a green test suite and were found when the owner first pressed a control; each is cheap to prevent when the code is written.

## Rules
1. Apply window insets (`safeDrawingPadding` or a Scaffold) to every screen that has controls, and do one on-device check that reaches every top-level control before the UI is called done.
2. Exercise every network method of an interface at least once in a unit test that builds the client with the production factory, against a mock server (a `@Body` Map with no converter factory crashes on first use).
3. Run anything that parses, merges or sorts a collection of unbounded size on `Dispatchers.Default` or IO, never on the default ViewModel dispatcher.
4. Keystore-bound data and `allowBackup` do not mix: set `allowBackup` false or exclude the file with backup rules, and check the manifest.
5. When a response format cannot be checked live, read every payload of that service with the same tolerance and test the wrapped and string-typed variants.

## Detection
- One client factory is used by both the production module and tests; each API method appears in a test reaching MockWebServer.
- `grep -n allowBackup app/src/main/AndroidManifest.xml` shows false, or backup rules exist.
- Insets modifiers appear in each screen composable.

Sources: L-20261130T184253Z-edge-to-edge-top-menu-under-status-bar, L-20261130T203001Z-retrofit-body-map-without-converter-crashed-first-use, L-20261130T203003Z-sync-work-ran-on-the-main-thread, L-20261130T203004Z-allow-backup-with-encrypted-preferences, L-20261130T203005Z-token-payload-read-as-strictly-as-nothing-else.
