import Foundation

/// Picks the best available translation provider: the on-device system
/// Translation framework when running macOS 15+, otherwise DeepL if the user
/// has supplied an API key, otherwise a no-op provider that surfaces a clear
/// "not set up" error instead of doing nothing silently.
enum TranslationProviderFactory {
    @MainActor
    static func makeProvider(deepLAPIKey: String?) -> TranslationProviding {
        if #available(macOS 15.0, *) {
            return SystemTranslationProvider()
        }
        if let deepLAPIKey, !deepLAPIKey.isEmpty {
            return DeepLTranslationProvider(apiKey: deepLAPIKey)
        }
        return UnavailableTranslationProvider()
    }
}
