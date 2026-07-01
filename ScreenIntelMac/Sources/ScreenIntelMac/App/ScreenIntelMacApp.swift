import AppKit

/// Plain AppKit entry point.
///
/// The original design used SwiftUI's `App`/`Scene` lifecycle
/// (`MenuBarExtra`, a singleton `Window(id:)` for History, and a `Settings`
/// scene with `SettingsLink` for Preferences), but `MenuBarExtra`, `Window`,
/// `openWindow`, and `SettingsLink` all require macOS 13+/14+ — newer than
/// this app's macOS 12.3 floor. `AppDelegate` manages an `NSStatusItem` and
/// plain `NSWindow`s hosting the same SwiftUI views instead, which is the
/// traditional, version-independent way to build a menu-bar-only utility.
@main
struct ScreenIntelMacMain {
    static func main() {
        guard #available(macOS 12.3, *) else {
            let alert = NSAlert()
            alert.messageText = "macOS 12.3 or later required"
            alert.informativeText = "ScreenIntelMac needs macOS 12.3 or later (for ScreenCaptureKit) to run."
            alert.alertStyle = .critical
            alert.runModal()
            exit(1)
        }

        let application = NSApplication.shared
        let delegate = AppDelegate()
        application.delegate = delegate
        application.run()
    }
}
