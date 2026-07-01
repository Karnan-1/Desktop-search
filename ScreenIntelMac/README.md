# ScreenIntelMac

A native macOS menu-bar utility that recreates the most useful desktop Google
Lens workflows: select any region of the screen, extract the text with
on-device OCR, then copy, translate, or search it — all from a global
keyboard shortcut, without leaving whatever app you're in.

Privacy-first: OCR always runs on-device via Apple's Vision framework. No
network call is ever made as part of capture or recognition. Translation is
the only feature that may leave the device, and only through an explicit,
swappable provider.

> **Targeting macOS 12.3 (Monterey), not 14.** The original design targeted
> macOS 14/Xcode 15+ to use `MenuBarExtra`, SwiftData, `SMAppService`, and
> Apple's on-device Translation framework. It was rebuilt for macOS 12.3 to
> run on older hardware that can't be upgraded past Monterey. See
> [Why macOS 12.3](#why-macos-123-not-14) for what that traded away.

## Prerequisites

- **To run:** macOS 12.3 (Monterey) or later — 12.3 specifically, since that's
  when ScreenCaptureKit (the capture backend) was introduced.
- **For translation:** a free [DeepL API key](https://www.deepl.com/pro-api),
  entered in Preferences. Apple's on-device Translation framework requires
  macOS 14.4+, so it isn't used here at all — see below.
- **To build:** Xcode 14.2 (the newest Xcode that still runs on Monterey) or
  a Swift 5.7 toolchain. `swift build` from the command line — no
  `.xcodeproj` involved.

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
deep-links straight to the relevant System Settings pane.

Toggling **Launch at Login** in Preferences will separately prompt once for
permission to control System Events (used to add/remove the login item —
see below). Neither permission is requested until the moment it's actually
needed.

### History & Settings

Every successful capture with recognized text is saved locally — timestamp,
text, detected language, target language, and average OCR confidence —
unless you turn history off in Preferences. Preview images are only kept if
you separately opt in to "retain captured images"; they're stored under
`~/Library/Application Support/com.screenintel.mac/Previews/`.

Preferences also cover: default translation target language, launch at
login, and a DeepL API key field (required for translation to work at all
on this OS floor).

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
├── App/          entry point (plain AppKit + NSStatusItem), DI container, capture state machine
├── Features/
│   ├── Capture/  per-display dimmed overlay + drag-select, ScreenCaptureKit capture
│   ├── OCR/      Vision-based text recognition + result models
│   ├── Translate/ TranslationProviding + DeepL implementation
│   ├── Search/   NSWorkspace browser handoff
│   ├── Results/  floating results panel (view + view model + NSPanel)
│   ├── History/  JSON-file-backed repository + history window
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

## Why macOS 12.3, not 14

This app was originally speced against macOS 14/Xcode 15+, using four APIs
that turned out to be newer than that: `SCScreenshotManager` (macOS 14),
SwiftData (macOS 14), `SMAppService` (macOS 13), and Apple's on-device
Translation framework (macOS 14.4+). All four required rework to run on
older hardware capped at macOS 12 (Monterey) by Apple's own compatibility
matrix, together with `MenuBarExtra`/`Window`/`Settings`/`SettingsLink`
(macOS 13/14 SwiftUI scene APIs) not being available either. What changed:

| Feature | macOS 14 design | macOS 12.3 replacement |
|---|---|---|
| Screenshot capture | `SCScreenshotManager.captureImage` (one-shot, macOS 14+) | `SCStream` + `SCStreamOutput`, grab the first frame, stop (ScreenCaptureKit itself is macOS 12.3+) |
| History storage | SwiftData `@Model` | Plain `Codable` struct array, persisted as JSON |
| Login item | `SMAppService.mainApp` | `NSAppleScript` driving System Events' Login Items (the long-standing pre-`SMAppService` mechanism) |
| Translation | On-device `Translation` framework (macOS 14.4+), DeepL fallback | DeepL only — the `Translation` module doesn't exist in SDKs old enough to still support macOS 12.3 |
| Menu bar / windows | SwiftUI `MenuBarExtra` + `Window(id:)` + `Settings` scene + `SettingsLink` | Plain `NSStatusItem` + `NSMenu` + manually managed `NSWindow`s hosting the same SwiftUI views |

The package's declared deployment target (`Package.swift`) is macOS 12.0;
the practical floor is 12.3, enforced via `Info.plist`'s
`LSMinimumSystemVersion` and `@available(macOS 12.3, *)` on the
ScreenCaptureKit-touching types (`ScreenRegionCapturer`, `CaptureCoordinator`,
`AppDelegate`). If somehow launched on macOS 12.0–12.2, `main()` shows an
alert explaining the actual requirement instead of crashing silently.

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
- **No onboarding beyond the OS permission prompts.** First-run experience is
  just "press ⌘⇧2, macOS asks for Screen Recording access."
- **No QR/barcode/object recognition, structured table/code capture, or
  local AI summarization.** OCR is plain-text recognition only.
- **No on-device translation, on any OS version.** DeepL is the only
  provider — see the table above for why.
- **Login item via AppleScript, not a modern API.** It works, but it's the
  legacy System Events mechanism (with its own one-time Automation
  permission prompt) rather than something sandboxable or App Store-safe;
  fine for a direct-download utility, worth revisiting if this ever needs
  to be sandboxed.
- **Not independently build-verified on macOS.** This was written and
  rewritten in a Linux container with no Swift toolchain and no access to
  AppKit/Vision/ScreenCaptureKit/Carbon/ServiceManagement/AppleScript —
  every API call was hand-checked against known signatures for both the
  original macOS 14 design and this macOS 12.3 rework, but `swift build` /
  `swift test` have not actually been run. Please run both on real macOS
  hardware before relying on this. If something doesn't compile, the
  highest-risk spots are: the Carbon hotkey handler
  (`Platform/Shortcuts/GlobalHotKeyManager.swift`), the `SCStream`-based
  single-frame capture (`Features/Capture/ScreenRegionCapturer.swift`), and
  the `NSAppleScript`-based login item (`Features/Settings/LaunchAtLoginManager.swift`)
  — those three use the least common APIs of the rework.
