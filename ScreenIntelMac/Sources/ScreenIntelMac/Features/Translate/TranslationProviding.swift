import Foundation

protocol TranslationProviding {
    func translate(text: String, source: String?, target: String) async throws -> TranslationResult
}
