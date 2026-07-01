import Foundation

/// Picks the best available translation provider.
///
/// The natural primary choice would be Apple's on-device system Translation
/// framework, but it requires macOS 14.4+ (and the `Translation` module
/// isn't even present in SDKs old enough to still support this app's macOS
/// 12.3 floor), so it isn't available here at all. DeepL is the sole
/// provider when the user supplies an API key; otherwise translation is a
/// no-op that surfaces a clear "not set up" error instead of doing nothing
/// silently.
enum TranslationProviderFactory {
    static func makeProvider(deepLAPIKey: String?) -> TranslationProviding {
        if let deepLAPIKey, !deepLAPIKey.isEmpty {
            return DeepLTranslationProvider(apiKey: deepLAPIKey)
        }
        return UnavailableTranslationProvider()
    }
}
