import Foundation

/// Registers/unregisters ScreenIntelMac as a login item.
///
/// `SMAppService` (the modern API for this) requires macOS 13, newer than
/// this app's macOS 12.3 floor. The long-standing fallback — scripting
/// System Events' Login Items list via `NSAppleScript` — works back to
/// very old macOS releases and is what this uses instead. The first toggle
/// prompts the user for Automation permission to control System Events
/// (see `NSAppleEventsUsageDescription` in Info.plist); this only fires the
/// moment the user actually flips the "Launch at Login" switch, not on launch.
final class LaunchAtLoginManager {
    private var appPath: String {
        Bundle.main.bundlePath
    }

    private var loginItemName: String {
        (Bundle.main.bundleURL.lastPathComponent as NSString).deletingPathExtension
    }

    func setEnabled(_ enabled: Bool) {
        let source: String
        if enabled {
            source = """
            tell application "System Events"
                if not (exists login item "\(loginItemName)") then
                    make login item at end with properties {path:"\(appPath)", hidden:false}
                end if
            end tell
            """
        } else {
            source = """
            tell application "System Events"
                if exists login item "\(loginItemName)" then
                    delete login item "\(loginItemName)"
                end if
            end tell
            """
        }

        var errorDict: NSDictionary?
        NSAppleScript(source: source)?.executeAndReturnError(&errorDict)
        if let errorDict {
            AppLogger.settings.error("Failed to update login item registration: \(errorDict)")
        }
    }
}
