import Foundation

/// A small, fixed catalog of common languages for the v1 target-language picker.
/// Codes are BCP-47 language tags, understood by both the system Translation
/// framework and the DeepL fallback provider.
struct TranslationLanguage: Codable, Equatable, Hashable, Identifiable {
    var code: String
    var displayName: String

    var id: String { code }

    static let english = TranslationLanguage(code: "en", displayName: "English")

    static let all: [TranslationLanguage] = [
        .english,
        TranslationLanguage(code: "es", displayName: "Spanish"),
        TranslationLanguage(code: "fr", displayName: "French"),
        TranslationLanguage(code: "de", displayName: "German"),
        TranslationLanguage(code: "it", displayName: "Italian"),
        TranslationLanguage(code: "pt", displayName: "Portuguese"),
        TranslationLanguage(code: "ja", displayName: "Japanese"),
        TranslationLanguage(code: "ko", displayName: "Korean"),
        TranslationLanguage(code: "zh", displayName: "Chinese (Simplified)"),
        TranslationLanguage(code: "ru", displayName: "Russian"),
        TranslationLanguage(code: "ar", displayName: "Arabic"),
        TranslationLanguage(code: "hi", displayName: "Hindi")
    ]
}
