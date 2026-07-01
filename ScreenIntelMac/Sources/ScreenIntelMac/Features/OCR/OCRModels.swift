import CoreGraphics

/// A single recognized line/block of text and where it sits in the source image.
struct OCRTextBlock: Equatable {
    let text: String
    let confidence: Float
    /// Normalized (0...1), bottom-left-origin bounding box, as returned by Vision.
    let normalizedBoundingBox: CGRect
}

/// The full result of running OCR on a captured image.
struct OCRResult: Equatable {
    let blocks: [OCRTextBlock]
    let detectedLanguage: String?

    /// All recognized text blocks joined with newlines, in the order Vision returned them.
    var fullText: String {
        blocks.map(\.text).joined(separator: "\n")
    }

    /// Mean confidence across all recognized blocks. `0` when nothing was recognized.
    var averageConfidence: Double {
        guard !blocks.isEmpty else { return 0 }
        let total = blocks.reduce(Float(0)) { $0 + $1.confidence }
        return Double(total) / Double(blocks.count)
    }

    var isEmpty: Bool {
        blocks.isEmpty || fullText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var isLowConfidence: Bool {
        OCRConfidencePolicy.isLowConfidence(averageConfidence: averageConfidence)
    }
}
