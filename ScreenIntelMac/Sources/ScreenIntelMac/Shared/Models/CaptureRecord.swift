import Foundation
import SwiftData

/// A single stored capture in the local history store.
@Model
final class CaptureRecord {
    @Attribute(.unique) var id: UUID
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
