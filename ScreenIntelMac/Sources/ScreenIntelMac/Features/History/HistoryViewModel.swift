import Foundation

@MainActor
final class HistoryViewModel: ObservableObject {
    @Published private(set) var records: [CaptureRecord] = []

    private let repository: HistoryRepository
    private let clipboard: ClipboardServicing
    private let previewStore: PreviewImageStore

    init(repository: HistoryRepository, clipboard: ClipboardServicing, previewStore: PreviewImageStore) {
        self.repository = repository
        self.clipboard = clipboard
        self.previewStore = previewStore
        reload()
    }

    func reload() {
        records = repository.fetchAll()
    }

    func copyText(of record: CaptureRecord) {
        clipboard.copy(text: record.recognizedText)
    }

    func delete(_ record: CaptureRecord) {
        if let path = record.previewImagePath {
            previewStore.deletePreview(atRelativePath: path)
        }
        repository.delete(record)
        reload()
    }

    func clearAll() {
        for record in records {
            if let path = record.previewImagePath {
                previewStore.deletePreview(atRelativePath: path)
            }
        }
        repository.clearAll()
        reload()
    }
}
