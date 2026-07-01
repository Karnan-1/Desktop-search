import Foundation

/// Every state the results panel can be in. Each one maps to a distinct UI
/// with a clear next action — there is no generic "something went wrong,
/// dismiss" dead end.
enum ResultsPanelState: Equatable {
    case processing
    case success(OCRResult)
    case lowConfidence(OCRResult)
    case noTextFound
    case permissionDenied
    case error(String)

    /// Classifies a completed OCR pass into the right display state.
    static func from(ocrResult: OCRResult) -> ResultsPanelState {
        if ocrResult.isEmpty {
            return .noTextFound
        }
        if ocrResult.isLowConfidence {
            return .lowConfidence(ocrResult)
        }
        return .success(ocrResult)
    }
}
