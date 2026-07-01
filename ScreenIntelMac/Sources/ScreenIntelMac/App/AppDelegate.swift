import AppKit
import SwiftUI

/// Owns the menu bar item and the app's two ancillary windows (History,
/// Preferences), plus the DI container and capture coordinator.
///
/// Marked `@available(macOS 12.3, *)` because it holds a `CaptureCoordinator`,
/// which needs ScreenCaptureKit (introduced in macOS 12.3) — see the note on
/// `CaptureCoordinator` itself.
@available(macOS 12.3, *)
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let dependencies = AppDependencies()
    private(set) lazy var coordinator = CaptureCoordinator(dependencies: dependencies)

    private var statusItem: NSStatusItem?
    private var historyWindow: NSWindow?
    private var preferencesWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        dependencies.hotKeyManager.register(dependencies.preferencesStore.preferences.captureShortcut) { [weak self] in
            self?.coordinator.startCapture()
        }
        setUpStatusItem()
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

    private func setUpStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "text.viewfinder", accessibilityDescription: "ScreenIntelMac")

        let menu = NSMenu()

        let captureItem = NSMenuItem(title: "Capture Screen", action: #selector(captureScreen), keyEquivalent: "")
        captureItem.target = self
        menu.addItem(captureItem)

        let historyItem = NSMenuItem(title: "History", action: #selector(showHistory), keyEquivalent: "")
        historyItem.target = self
        menu.addItem(historyItem)

        let preferencesItem = NSMenuItem(title: "Preferences…", action: #selector(showPreferences), keyEquivalent: ",")
        preferencesItem.target = self
        menu.addItem(preferencesItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        item.menu = menu
        statusItem = item
    }

    @objc private func captureScreen() {
        coordinator.startCapture()
    }

    @objc private func showHistory() {
        if historyWindow == nil {
            let viewModel = HistoryViewModel(
                repository: dependencies.historyRepository,
                clipboard: dependencies.clipboard,
                previewStore: dependencies.previewImageStore
            )
            historyWindow = makeAuxiliaryWindow(title: "History", size: NSSize(width: 480, height: 360)) {
                HistoryWindowView(viewModel: viewModel)
            }
        }
        show(historyWindow)
    }

    @objc private func showPreferences() {
        if preferencesWindow == nil {
            let viewModel = SettingsViewModel(
                store: dependencies.preferencesStore,
                loginManager: dependencies.loginManager,
                clearHistory: { [weak self] in self?.dependencies.historyRepository.clearAll() }
            )
            preferencesWindow = makeAuxiliaryWindow(title: "Preferences", size: NSSize(width: 420, height: 420)) {
                SettingsView(viewModel: viewModel)
            }
        }
        show(preferencesWindow)
    }

    @objc private func quit() {
        NSApplication.shared.terminate(nil)
    }

    private func makeAuxiliaryWindow<Content: View>(
        title: String,
        size: NSSize,
        @ViewBuilder content: () -> Content
    ) -> NSWindow {
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = title
        window.contentView = NSHostingView(rootView: content())
        window.isReleasedWhenClosed = false
        window.center()
        return window
    }

    private func show(_ window: NSWindow?) {
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
