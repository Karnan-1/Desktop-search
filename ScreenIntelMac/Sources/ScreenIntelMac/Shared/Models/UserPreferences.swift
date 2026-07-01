import Foundation

/// All user-configurable app settings, persisted as a single JSON blob in
/// `UserDefaults`. This is a handful of scalar settings, so a dedicated
/// store (e.g. SwiftData) would be overkill.
struct UserPreferences: Codable, Equatable {
    var targetLanguageCode: String
    var launchAtLogin: Bool
    var saveHistory: Bool
    var retainCapturedImages: Bool
    var captureShortcut: ShortcutBinding
    /// Optional user-supplied DeepL API key, used as the translation fallback
    /// provider when the system Translation framework is unavailable
    /// (pre-macOS 15). Never hardcoded.
    var deepLAPIKey: String?

    static let `default` = UserPreferences(
        targetLanguageCode: TranslationLanguage.english.code,
        launchAtLogin: false,
        saveHistory: true,
        retainCapturedImages: false,
        captureShortcut: .defaultCaptureShortcut,
        deepLAPIKey: nil
    )
}
