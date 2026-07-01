import Foundation

/// A single stored capture in the local history store.
///
/// SwiftData (the originally natural fit for this) requires macOS 14, newer
/// than this app's macOS 12.3 floor, so history is a plain `Codable` array
/// persisted as JSON by `HistoryRepository` instead.
struct CaptureRecord: Codable, Identifiable, Equatable {
    let id: UUID
    var timestamp: Date
    var recognizedText: String
    var detectedSourceLanguage: String?
    var targetLanguage: String?
    var averageConfidence: Double
    /// Relative path under the app's Previews directory, if the user opted in to retaining images.
    var previewImagePath: String?

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        recognizedText: String,
        detectedSourceLanguage: String? = nil,
        targetLanguage: String? = nil,
        averageConfidence: Double,
        previewImagePath: String? = nil
    ) {
        self.id = id
        self.timestamp = timestamp
        self.recognizedText = recognizedText
        self.detectedSourceLanguage = detectedSourceLanguage
        self.targetLanguage = targetLanguage
        self.averageConfidence = averageConfidence
        self.previewImagePath = previewImagePath
    }
}
