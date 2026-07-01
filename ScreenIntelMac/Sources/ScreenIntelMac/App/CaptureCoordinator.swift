import AppKit
import Foundation

/// The single state the whole capture flow moves through.
enum CaptureFlowState: Equatable {
    case idle
    case selectingRegion
    case capturing
    case ocrProcessing
    case showingResults
}

/// Drives the entire capture flow through one explicit state machine.
///
/// Everything that could otherwise race — a second shortcut press while a
/// capture is already in flight, the results panel being dismissed while
/// OCR is still running, a permission prompt overlapping with region
/// selection — is prevented by routing every transition through this single
/// place instead of letting each feature manage its own local state.
///
/// Marked `@available(macOS 12.3, *)` because it owns a `ScreenRegionCapturer`,
/// which needs ScreenCaptureKit (introduced in macOS 12.3) — that's the app's
/// real practical floor even though the package's declared deployment target
/// is macOS 12.0.
@available(macOS 12.3, *)
@MainActor
final class CaptureCoordinator {
    private(set) var state: CaptureFlowState = .idle

    private let dependencies: AppDependencies
    private let regionSelectionController = RegionSelectionController()
    private let screenCapturer = ScreenRegionCapturer()
    private var resultsPanelController: ResultsPanelController?

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
    }

    /// Entry point for both the global shortcut and the menu bar's
    /// "Capture Screen" item. A capture already in flight ignores re-triggers
    /// rather than starting a second, overlapping flow.
    func startCapture() {
        guard state == .idle else { return }
        Task { await runCaptureFlow() }
    }

    private func runCaptureFlow() async {
        if dependencies.permissionCoordinator.currentStatus() != .granted {
            let granted = dependencies.permissionCoordinator.requestAccess()
            if !granted {
                presentResults(.permissionDenied, near: NSEvent.mouseLocation)
                return
            }
        }

        state = .selectingRegion
        guard let region = await regionSelectionController.presentSelection() else {
            state = .idle
            return
        }

        state = .capturing
        let anchorPoint = CGPoint(x: region.globalRect.maxX, y: region.globalRect.minY)

        let image: CGImage
        do {
            image = try await screenCapturer.capture(region)
        } catch {
            state = .idle
            presentResults(.error(errorMessage(for: error)), near: anchorPoint)
            return
        }

        state = .ocrProcessing
        do {
            let result = try await dependencies.ocrProvider.recognizeText(in: image)
            if !result.isEmpty {
                saveHistoryRecordIfNeeded(result: result, image: image)
            }
            presentResults(.from(ocrResult: result), near: anchorPoint)
        } catch {
            state = .idle
            presentResults(.error(errorMessage(for: error)), near: anchorPoint)
        }
    }

    private func saveHistoryRecordIfNeeded(result: OCRResult, image: CGImage) {
        let preferences = dependencies.preferencesStore.preferences
        guard preferences.saveHistory else { return }

        let recordID = UUID()
        var previewPath: String?
        if preferences.retainCapturedImages {
            previewPath = dependencies.previewImageStore.savePreview(image, id: recordID)
        }

        let record = CaptureRecord(
            id: recordID,
            recognizedText: result.fullText,
            detectedSourceLanguage: result.detectedLanguage,
            targetLanguage: preferences.targetLanguageCode,
            averageConfidence: result.averageConfidence,
            previewImagePath: previewPath
        )
        dependencies.historyRepository.add(record)
    }

    private func presentResults(_ panelState: ResultsPanelState, near point: CGPoint) {
        state = .showingResults

        let preferences = dependencies.preferencesStore.preferences
        let targetLanguage = TranslationLanguage.all.first { $0.code == preferences.targetLanguageCode } ?? .english

        let translateViewModel = TranslateTabViewModel(
            provider: dependencies.makeTranslationProvider(),
            clipboard: dependencies.clipboard
        )

        let viewModel = ResultsPanelViewModel(
            state: panelState,
            translateViewModel: translateViewModel,
            targetLanguage: targetLanguage,
            clipboard: dependencies.clipboard,
            searchProvider: dependencies.searchProvider,
            permissionCoordinator: dependencies.permissionCoordinator
        )
        viewModel.onRecapture = { [weak self] in
            self?.resultsPanelController?.dismiss()
            self?.startCapture()
        }

        let controller = ResultsPanelController(viewModel: viewModel)
        controller.onDidDismiss = { [weak self] in
            self?.state = .idle
        }
        resultsPanelController = controller
        controller.present(near: point)
    }

    private func errorMessage(for error: Error) -> String {
        if let captureError = error as? ScreenCaptureError {
            switch captureError {
            case .noMatchingDisplay:
                return "Couldn't find the display that was captured. Please try again."
            case .captureFailed(let message):
                return message
            }
        }
        if let ocrError = error as? OCRError {
            switch ocrError {
            case .recognitionFailed(let message):
                return message
            }
        }
        return error.localizedDescription
    }
}
