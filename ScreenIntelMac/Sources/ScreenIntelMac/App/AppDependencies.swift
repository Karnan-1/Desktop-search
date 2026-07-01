import Foundation
import SwiftData

/// Composition root: builds every concrete service once and hands out the
/// protocol-typed references features depend on.
@MainActor
final class AppDependencies {
    let preferencesStore: PreferencesStore
    let clipboard: ClipboardServicing
    let searchProvider: SearchProviding
    let permissionCoordinator: ScreenRecordingPermissionCoordinator
    let ocrProvider: OCRProviding
    let loginManager: LaunchAtLoginManager
    let historyRepository: HistoryRepository
    let previewImageStore: PreviewImageStore
    let hotKeyManager: GlobalHotKeyManager

    init() {
        preferencesStore = PreferencesStore()
        clipboard = SystemClipboard()
        searchProvider = WorkspaceSearchProvider()
        permissionCoordinator = ScreenRecordingPermissionCoordinator()
        ocrProvider = VisionOCRProvider()
        loginManager = LaunchAtLoginManager()
        historyRepository = HistoryRepository(modelContainer: HistoryRepository.makeDefaultContainer())
        previewImageStore = PreviewImageStore()
        hotKeyManager = GlobalHotKeyManager()
    }

    /// Translation providers are chosen fresh each time they're needed since
    /// the choice depends on the (mutable) DeepL API key preference.
    func makeTranslationProvider() -> TranslationProviding {
        TranslationProviderFactory.makeProvider(deepLAPIKey: preferencesStore.preferences.deepLAPIKey)
    }
}
