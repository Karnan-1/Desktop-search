import SwiftUI

@main
struct ScreenIntelMacApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @Environment(\.openWindow) private var openWindow

    var body: some Scene {
        MenuBarExtra("ScreenIntelMac", systemImage: "text.viewfinder") {
            MenuBarContentView(
                onCapture: { appDelegate.coordinator.startCapture() },
                onOpenHistory: { openWindow(id: "history") }
            )
        }

        Window("History", id: "history") {
            HistoryWindowView(
                viewModel: HistoryViewModel(
                    repository: appDelegate.dependencies.historyRepository,
                    clipboard: appDelegate.dependencies.clipboard,
                    previewStore: appDelegate.dependencies.previewImageStore
                )
            )
        }
        .windowResizability(.contentSize)

        Settings {
            SettingsView(
                viewModel: SettingsViewModel(
                    store: appDelegate.dependencies.preferencesStore,
                    loginManager: appDelegate.dependencies.loginManager,
                    clearHistory: { appDelegate.dependencies.historyRepository.clearAll() }
                )
            )
        }
    }
}
