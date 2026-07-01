import Foundation

struct TranslationResult: Equatable {
    let translatedText: String
    let sourceLanguage: String?
    let targetLanguage: String
}

enum TranslationError: Error, LocalizedError, Equatable {
    case unavailable
    case requestFailed(String)

    var errorDescription: String? {
        switch self {
        case .unavailable:
            return "Translation isn't set up yet. Add a DeepL API key in Preferences, or use macOS 15+ for on-device translation."
        case .requestFailed(let message):
            return message
        }
    }
}
