import Foundation

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var preferences: UserPreferences {
        didSet { store.preferences = preferences }
    }

    let availableLanguages = TranslationLanguage.all

    private let store: PreferencesStore
    private let loginManager: LaunchAtLoginManager
    private let clearHistory: () -> Void

    init(store: PreferencesStore, loginManager: LaunchAtLoginManager, clearHistory: @escaping () -> Void) {
        self.store = store
        self.loginManager = loginManager
        self.clearHistory = clearHistory
        self.preferences = store.preferences
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        loginManager.setEnabled(enabled)
        preferences.launchAtLogin = enabled
    }

    func setTargetLanguage(code: String) {
        preferences.targetLanguageCode = code
    }

    func setSaveHistory(_ enabled: Bool) {
        preferences.saveHistory = enabled
        if !enabled {
            preferences.retainCapturedImages = false
        }
    }

    func setRetainCapturedImages(_ enabled: Bool) {
        preferences.retainCapturedImages = enabled
    }

    func setDeepLAPIKey(_ key: String) {
        preferences.deepLAPIKey = key.isEmpty ? nil : key
    }

    func clearHistoryTapped() {
        clearHistory()
    }
}
