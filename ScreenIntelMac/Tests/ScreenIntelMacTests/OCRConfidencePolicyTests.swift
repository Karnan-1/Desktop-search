import XCTest
@testable import ScreenIntelMac

final class OCRConfidencePolicyTests: XCTestCase {
    func testBelowThresholdIsLowConfidence() {
        XCTAssertTrue(OCRConfidencePolicy.isLowConfidence(averageConfidence: 0.1))
        XCTAssertTrue(OCRConfidencePolicy.isLowConfidence(averageConfidence: 0.34))
    }

    func testAtOrAboveThresholdIsNotLowConfidence() {
        XCTAssertFalse(OCRConfidencePolicy.isLowConfidence(averageConfidence: 0.35))
        XCTAssertFalse(OCRConfidencePolicy.isLowConfidence(averageConfidence: 0.9))
        XCTAssertFalse(OCRConfidencePolicy.isLowConfidence(averageConfidence: 1.0))
    }

    func testCustomThresholdIsRespected() {
        XCTAssertTrue(OCRConfidencePolicy.isLowConfidence(averageConfidence: 0.5, threshold: 0.6))
        XCTAssertFalse(OCRConfidencePolicy.isLowConfidence(averageConfidence: 0.5, threshold: 0.4))
    }

    func testOCRResultAverageConfidenceAndEmptiness() {
        let empty = OCRResult(blocks: [], detectedLanguage: nil)
        XCTAssertEqual(empty.averageConfidence, 0)
        XCTAssertTrue(empty.isEmpty)

        let blocks = [
            OCRTextBlock(text: "Hello", confidence: 0.9, normalizedBoundingBox: .zero),
            OCRTextBlock(text: "World", confidence: 0.5, normalizedBoundingBox: .zero)
        ]
        let result = OCRResult(blocks: blocks, detectedLanguage: "en")
        XCTAssertEqual(result.averageConfidence, 0.7, accuracy: 0.0001)
        XCTAssertFalse(result.isEmpty)
        XCTAssertEqual(result.fullText, "Hello\nWorld")
    }

    func testWhitespaceOnlyBlocksCountAsEmpty() {
        let blocks = [OCRTextBlock(text: "   ", confidence: 0.9, normalizedBoundingBox: .zero)]
        let result = OCRResult(blocks: blocks, detectedLanguage: nil)
        XCTAssertTrue(result.isEmpty)
    }
}
