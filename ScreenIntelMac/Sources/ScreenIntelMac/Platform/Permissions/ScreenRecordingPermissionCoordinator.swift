import AppKit
import CoreGraphics

/// Checks and requests the Screen Recording permission required for any
/// capture to succeed.
///
/// This deliberately never requests any other permission — Screen Recording
/// is the only one the core capture loop needs, and it's requested only at
/// the moment of first capture, not on launch.
final class ScreenRecordingPermissionCoordinator {
    private static let systemPreferencesURL = URL(
        string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture"
    )!

    /// Checks current status without triggering the OS permission prompt.
    func currentStatus() -> PermissionState {
        CGPreflightScreenCaptureAccess() ? .granted : .denied
    }

    /// Triggers the OS permission dialog if the app has never been prompted
    /// for this permission before. If the user has already denied it, macOS
    /// will not show the dialog again; the caller should fall back to
    /// `openSystemSettings()` in that case.
    @discardableResult
    func requestAccess() -> Bool {
        CGRequestScreenCaptureAccess()
    }

    /// Deep-links into System Settings' Screen Recording privacy pane.
    func openSystemSettings() {
        NSWorkspace.shared.open(Self.systemPreferencesURL)
    }
}
