import Foundation

/// JSON-file-backed store for `CaptureRecord`s, kept under
/// `~/Library/Application Support/<bundle-id>/history.json`.
///
/// SwiftData would normally be the natural fit here, but it requires macOS
/// 14, newer than this app's macOS 12.3 floor — a flat JSON array is more
/// than enough for a local capture history of this size.
@MainActor
final class HistoryRepository {
    private static let fileName = "history.json"

    private let fileURL: URL

    init(bundleIdentifier: String = Bundle.main.bundleIdentifier ?? "com.screenintel.mac") {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let directory = appSupport.appendingPathComponent(bundleIdentifier, isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        fileURL = directory.appendingPathComponent(Self.fileName)
    }

    func add(_ record: CaptureRecord) {
        var records = fetchAll()
        records.insert(record, at: 0)
        save(records)
    }

    func fetchAll() -> [CaptureRecord] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        let records = (try? JSONDecoder().decode([CaptureRecord].self, from: data)) ?? []
        return records.sorted { $0.timestamp > $1.timestamp }
    }

    func delete(_ record: CaptureRecord) {
        var records = fetchAll()
        records.removeAll { $0.id == record.id }
        save(records)
    }

    func clearAll() {
        save([])
    }

    private func save(_ records: [CaptureRecord]) {
        do {
            let data = try JSONEncoder().encode(records)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            AppLogger.history.error("Failed to save history store: \(error.localizedDescription)")
        }
    }
}
