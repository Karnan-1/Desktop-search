# ScreenIntelMac

A native macOS menu-bar utility that recreates the most useful desktop Google
Lens workflows: select any region of the screen, extract the text with
on-device OCR, then copy, translate, or search it — all from a global
keyboard shortcut, without leaving whatever app you're in.

Privacy-first: OCR always runs on-device via Apple's Vision framework. No
network call is ever made as part of capture or recognition. Translation is
the only feature that may leave the device, and only through an explicit,
swappable provider.

## Prerequisites

- **To run:** macOS 14 (Sonoma) or later.
- **For on-device translation:** macOS 15 (Sequoia) or later. On macOS 14,
  translation falls back to DeepL (if you supply an API key) or is disabled
  with a clear "not set up" message.
- **To build:** Xcode 15+ or the Swift 5.10 toolchain (`swift build` from the
  command line — no `.xcodeproj` involved).

## Build

```sh
swift build -c release
```

Or produce a distributable `.app` bundle:

```sh
Scripts/build-app.sh release   # defaults to "release" if omitted
```

This assembles `dist/ScreenIntelMac.app` and ad-hoc code-signs it
(`codesign --sign -`), which is required for the Screen Recording permission
grant to persist across launches. Since this ships outside the Mac App
Store, first launch requires right-click → Open (or clearing the quarantine
flag) rather than a double-click, per standard Gatekeeper behavior for
ad-hoc-signed apps.

## Run

```sh
open dist/ScreenIntelMac.app
```

The app has no Dock icon and no main window — it lives entirely in the menu
bar (a small icon near the clock). Click it for **Capture Screen**,
**History**, **Preferences…**, and **Quit**.

### Capture flow

1. Press **⌘⇧2** from anywhere (matches macOS's built-in region-screenshot
   shortcut), or choose **Capture Screen** from the menu bar.
2. All connected displays dim; drag a rectangle around the text you want.
   Press **Escape** to cancel.
3. On-device OCR runs on the captured region. A small floating panel appears
   near the capture with three tabs:
   - **Text** — the recognized text, selectable, with **Copy All**.
   - **Translate** — translate to your configured target language on
     demand, with **Copy Translation**.
   - **Search** — search the recognized text in your default browser.
4. Press **Escape** or click outside the panel to dismiss it — this never
   disrupts whatever app was frontmost before you triggered capture.

### Permissions

The first capture attempt checks Screen Recording access. If it isn't
granted, macOS prompts you; if you've already denied it, the results panel
shows a **Screen Recording permission required** state with a button that
deep-links straight to the relevant System Settings pane. No other
permission is ever requested.

### History & Settings

Every successful capture with recognized text is saved locally (SwiftData)
— timestamp, text, detected language, target language, and average OCR
confidence — unless you turn history off in Preferences. Preview images are
only kept if you separately opt in to "retain captured images"; they're
stored under `~/Library/Application Support/com.screenintel.mac/Previews/`.

Preferences also cover: default translation target language, launch at
login (via `SMAppService`, a real login-item registration, not just a
stored flag), and a DeepL API key field for the translation fallback on
macOS < 15.

## Test

```sh
swift test
```

Covers pure logic that doesn't require driving AppKit/Vision/ScreenCaptureKit:
the Google search / Lens URL builder (including special-character encoding)
and the OCR low-confidence threshold policy, plus `UserPreferences`
Codable round-tripping and the default shortcut binding.

## Architecture

```
Sources/ScreenIntelMac/
├── App/          entry point (MenuBarExtra scene), DI container, capture state machine
├── Features/
│   ├── Capture/  per-display dimmed overlay + drag-select, ScreenCaptureKit capture
│   ├── OCR/      Vision-based text recognition + result models
│   ├── Translate/ TranslationProviding + system/DeepL implementations
│   ├── Search/   NSWorkspace browser handoff
│   ├── Results/  floating results panel (view + view model + NSPanel)
│   ├── History/  SwiftData model + repository + history window
│   └── Settings/ preferences store + settings view
├── Platform/     permissions, clipboard, logging, global hotkey (Carbon)
└── Shared/       models, design-system constants, coordinate-conversion utilities
```

The whole capture flow is driven by one explicit state machine
(`CaptureCoordinator`): `idle → selectingRegion → capturing → ocrProcessing →
showingResults → (back to idle on dismiss/error)`. Every transition —
including permission prompts, overlay dismissal, and async OCR completing —
goes through this single place, which is what prevents those async steps
from racing each other into an inconsistent UI.

## Known gaps

This is a v1 pass. Explicitly out of scope, called out here rather than
silently missing:

- **Custom shortcut rebinding UI.** The binding is structurally ready
  (`ShortcutBinding` is stored in `UserPreferences` and read by
  `GlobalHotKeyManager`), but v1 only ships the fixed ⌘⇧2 default — there's
  no Preferences UI to change it yet.
- **Google image search (Lens).** `SearchProviding.searchImage(_:)` and
  `SearchURLBuilder.googleLensImageSearchURL(for:)` are implemented, but
  nothing in the app currently calls them — v1 doesn't host captured images
  anywhere publicly reachable, which a Lens image-URL search requires. Text
  search is fully wired up.
- **No onboarding beyond the OS permission prompt.** First-run experience is
  just "press ⌘⇧2, macOS asks for Screen Recording access."
- **No QR/barcode/object recognition, structured table/code capture, or
  local AI summarization.** OCR is plain-text recognition only.
- **Not independently build-verified on macOS.** This was written in a
  Linux container with no Swift toolchain and no access to
  AppKit/Vision/ScreenCaptureKit/Carbon/Translation/ServiceManagement —
  every API call was hand-checked against known signatures, but
  `swift build` / `swift test` have not actually been run. Please run both
  on real macOS hardware before relying on this; if something doesn't
  compile, it's most likely a small signature mismatch in one of the
  Carbon hotkey calls or the `.translationTask` bridge, since those are the
  two spots using the least common APIs.
- **Translation session reuse.** `SystemTranslationProvider` requests a
  fresh `TranslationSession` on every call rather than caching one per
  language pair. Fine for v1's on-demand usage pattern, but worth revisiting
  if translation is ever triggered more frequently (e.g. auto-translate on
  capture).
