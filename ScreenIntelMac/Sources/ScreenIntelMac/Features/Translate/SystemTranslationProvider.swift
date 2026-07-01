import AppKit
import SwiftUI
import Translation

/// Primary translation provider: Apple's on-device Translation framework.
///
/// The subtlety here is that `TranslationSession` has no public initializer
/// — it's only ever vended through SwiftUI's `.translationTask(_:action:)`
/// view modifier. To expose it as a plain `async throws` call to
/// non-SwiftUI code, `TranslationSessionBridge` keeps one hidden, off-screen
/// window alive for the app's lifetime hosting a trivial SwiftUI view whose
/// body attaches `.translationTask`, and bridges the session it receives
/// back to callers via a `CheckedContinuation`.
@available(macOS 15.0, *)
final class SystemTranslationProvider: TranslationProviding {
    private let bridge: TranslationSessionBridge

    @MainActor
    init() {
        self.bridge = TranslationSessionBridge()
    }

    func translate(text: String, source: String?, target: String) async throws -> TranslationResult {
        let session = try await bridge.session(source: source, target: target)
        do {
            let response = try await session.translate(text)
            return TranslationResult(
                translatedText: response.targetText,
                sourceLanguage: source,
                targetLanguage: target
            )
        } catch {
            throw TranslationError.requestFailed(error.localizedDescription)
        }
    }
}

@available(macOS 15.0, *)
@MainActor
private final class TranslationBridgeState: ObservableObject {
    @Published var configuration: TranslationSession.Configuration?
    var pendingContinuation: CheckedContinuation<TranslationSession, Error>?
}

@available(macOS 15.0, *)
private struct TranslationBridgeView: View {
    @ObservedObject var state: TranslationBridgeState

    var body: some View {
        Color.clear
            .frame(width: 1, height: 1)
            .translationTask(state.configuration) { session in
                state.pendingContinuation?.resume(returning: session)
                state.pendingContinuation = nil
            }
    }
}

/// Owns the hidden window that keeps a SwiftUI `.translationTask` alive for
/// the whole app lifetime, and turns "give me a session for this language
/// pair" into an `async throws` call.
///
/// The window must be genuinely ordered in (just invisible and positioned
/// off-screen) — a window with `isVisible = false` never lays out its
/// SwiftUI content, so `.translationTask` would simply never fire.
@available(macOS 15.0, *)
@MainActor
private final class TranslationSessionBridge {
    private let state = TranslationBridgeState()
    private var window: NSWindow?

    init() {
        let hostingView = NSHostingView(rootView: TranslationBridgeView(state: state))
        let window = NSWindow(
            contentRect: NSRect(x: -10_000, y: -10_000, width: 1, height: 1),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isReleasedWhenClosed = false
        window.contentView = hostingView
        window.alphaValue = 0
        window.ignoresMouseEvents = true
        window.orderFrontRegardless()
        self.window = window
    }

    func session(source: String?, target: String) async throws -> TranslationSession {
        try await withCheckedThrowingContinuation { continuation in
            state.pendingContinuation = continuation
            // Force a nil -> value transition so `.translationTask` reliably
            // refires even when requesting the same language pair as last time.
            state.configuration = nil
            DispatchQueue.main.async { [state] in
                let sourceLanguage = source.map { Locale.Language(identifier: $0) }
                let targetLanguage = Locale.Language(identifier: target)
                state.configuration = TranslationSession.Configuration(
                    source: sourceLanguage,
                    target: targetLanguage
                )
            }
        }
    }
}
