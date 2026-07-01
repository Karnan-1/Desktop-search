import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let dependencies = AppDependencies()
    private(set) lazy var coordinator = CaptureCoordinator(dependencies: dependencies)

    func applicationDidFinishLaunching(_ notification: Notification) {
        dependencies.hotKeyManager.register(dependencies.preferencesStore.preferences.captureShortcut) { [weak self] in
            self?.coordinator.startCapture()
        }
        AppLogger.app.info("ScreenIntelMac launched.")
    }

    func applicationWillTerminate(_ notification: Notification) {
        dependencies.hotKeyManager.unregister()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Menu-bar-only app: closing the History/Preferences window should
        // never quit the app.
        false
    }
}
