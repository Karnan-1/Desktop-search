import Foundation

/// A no-op provider used when neither the system Translation framework
/// (pre-macOS 15) nor a DeepL API key is configured, so the UI can show an
/// actionable "not set up" message instead of silently doing nothing.
final class UnavailableTranslationProvider: TranslationProviding {
    func translate(text: String, source: String?, target: String) async throws -> TranslationResult {
        throw TranslationError.unavailable
    }
}
