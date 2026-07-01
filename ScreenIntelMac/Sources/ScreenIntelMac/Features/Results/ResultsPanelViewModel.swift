import Foundation

@MainActor
final class ResultsPanelViewModel: ObservableObject {
    enum Tab: Hashable {
        case text, translate, search
    }

    @Published var state: ResultsPanelState
    @Published var selectedTab: Tab = .text
    @Published var didCopyText = false

    let translateViewModel: TranslateTabViewModel
    let targetLanguage: TranslationLanguage

    private let clipboard: ClipboardServicing
    private let searchProvider: SearchProviding
    private let permissionCoordinator: ScreenRecordingPermissionCoordinator

    /// Called when the panel should close (Escape, click-outside, or an
    /// explicit dismiss action from a state view).
    var onDismiss: (() -> Void)?
    /// Called when a state view offers "recapture" as its next action.
    var onRecapture: (() -> Void)?

    init(
        state: ResultsPanelState,
        translateViewModel: TranslateTabViewModel,
        targetLanguage: TranslationLanguage,
        clipboard: ClipboardServicing,
        searchProvider: SearchProviding,
        permissionCoordinator: ScreenRecordingPermissionCoordinator
    ) {
        self.state = state
        self.translateViewModel = translateViewModel
        self.targetLanguage = targetLanguage
        self.clipboard = clipboard
        self.searchProvider = searchProvider
        self.permissionCoordinator = permissionCoordinator
    }

    var recognizedResult: OCRResult? {
        switch state {
        case .success(let result), .lowConfidence(let result):
            return result
        default:
            return nil
        }
    }

    var recognizedText: String? {
        recognizedResult?.fullText
    }

    var showsTabs: Bool {
        recognizedResult != nil
    }

    func copyAllText() {
        guard let text = recognizedText else { return }
        clipboard.copy(text: text)
        flashCopyFeedback()
    }

    func translate() async {
        guard let result = recognizedResult else { return }
        await translateViewModel.translate(
            text: result.fullText,
            source: result.detectedLanguage,
            target: targetLanguage.code
        )
    }

    func searchInBrowser() {
        guard let text = recognizedText else { return }
        searchProvider.searchText(text)
    }

    func openScreenRecordingSettings() {
        permissionCoordinator.openSystemSettings()
    }

    func dismiss() {
        onDismiss?()
    }

    func recapture() {
        onRecapture?()
    }

    private func flashCopyFeedback() {
        didCopyText = true
        Task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            didCopyText = false
        }
    }
}
