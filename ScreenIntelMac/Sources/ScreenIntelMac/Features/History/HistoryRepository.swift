import Foundation
import SwiftData

/// Thin wrapper over a SwiftData `ModelContainer`/`ModelContext` for
/// `CaptureRecord` CRUD.
@MainActor
final class HistoryRepository {
    private let modelContainer: ModelContainer
    private var context: ModelContext { modelContainer.mainContext }

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }

    static func makeDefaultContainer() -> ModelContainer {
        let schema = Schema([CaptureRecord.self])
        let configuration = ModelConfiguration(schema: schema)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to create the local history store: \(error)")
        }
    }

    func add(_ record: CaptureRecord) {
        context.insert(record)
        save()
    }

    func fetchAll() -> [CaptureRecord] {
        let descriptor = FetchDescriptor<CaptureRecord>(sortBy: [SortDescriptor(\.timestamp, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }

    func delete(_ record: CaptureRecord) {
        context.delete(record)
        save()
    }

    func clearAll() {
        fetchAll().forEach { context.delete($0) }
        save()
    }

    private func save() {
        do {
            try context.save()
        } catch {
            AppLogger.history.error("Failed to save history store: \(error.localizedDescription)")
        }
    }
}
