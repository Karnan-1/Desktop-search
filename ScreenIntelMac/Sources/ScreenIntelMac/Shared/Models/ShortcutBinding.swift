import Foundation

/// A key code + modifier flag pairing for a global hotkey.
///
/// Key codes and modifier flags follow the Carbon `HIToolbox` conventions
/// (`kVK_*` virtual key codes and `cmdKey`/`shiftKey`/etc. modifier masks),
/// since that's the API actually used to register the hotkey.
struct ShortcutBinding: Codable, Equatable {
    var keyCode: UInt32
    var modifierFlags: UInt32

    /// Default binding: Command+Shift+2, matching macOS's built-in region-screenshot shortcut.
    /// kVK_ANSI_2 = 0x13. cmdKey (0x0100) | shiftKey (0x0200).
    static let defaultCaptureShortcut = ShortcutBinding(keyCode: 0x13, modifierFlags: 0x0100 | 0x0200)
}
