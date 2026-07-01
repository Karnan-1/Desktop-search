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
    /// Optional user-supplied DeepL API key — DeepL is the only translation
    /// provider on this app's macOS 12.3 floor. Never hardcoded.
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
