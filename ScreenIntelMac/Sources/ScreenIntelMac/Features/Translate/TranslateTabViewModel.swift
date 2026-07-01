import Foundation

/// Drives the Results panel's Translate tab: translation runs on demand
/// (not automatically on capture), so this owns its own small load/success/
/// failure state independent of the panel's overall capture state.
@MainActor
final class TranslateTabViewModel: ObservableObject {
    enum State: Equatable {
        case idle
        case translating
        case success(TranslationResult)
        case failure(String)
    }

    @Published private(set) var state: State = .idle

    private let provider: TranslationProviding
    private let clipboard: ClipboardServicing

    init(provider: TranslationProviding, clipboard: ClipboardServicing) {
        self.provider = provider
        self.clipboard = clipboard
    }

    func translate(text: String, source: String?, target: String) async {
        state = .translating
        do {
            let result = try await provider.translate(text: text, source: source, target: target)
            state = .success(result)
        } catch {
            state = .failure(error.localizedDescription)
        }
    }

    func copyTranslation() {
        guard case .success(let result) = state else { return }
        clipboard.copy(text: result.translatedText)
    }

    func reset() {
        state = .idle
    }
}
