import Foundation

/// Pure decision logic for whether an OCR result is trustworthy enough to
/// present as-is, kept free of any Vision/Foundation framework dependency so
/// it's directly unit-testable.
enum OCRConfidencePolicy {
    /// Below this average confidence, the UI should flag the result as
    /// low-confidence and suggest recapturing rather than presenting it as
    /// something the user should trust outright.
    static let defaultLowConfidenceThreshold: Double = 0.35

    static func isLowConfidence(
        averageConfidence: Double,
        threshold: Double = defaultLowConfidenceThreshold
    ) -> Bool {
        averageConfidence < threshold
    }
}
