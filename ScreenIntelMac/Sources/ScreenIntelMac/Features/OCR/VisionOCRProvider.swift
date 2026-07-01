import CoreGraphics
import NaturalLanguage
import Vision

enum OCRError: Error {
    case recognitionFailed(String)
}

/// On-device text recognition backed by Apple's Vision framework. No network
/// call is ever made as part of this — that's the whole point of the privacy
/// guarantee for the core capture loop.
final class VisionOCRProvider: OCRProviding {
    func recognizeText(in image: CGImage) async throws -> OCRResult {
        let observations = try await performRecognition(on: image)
        let blocks = observations.compactMap(makeTextBlock)
        let fullText = blocks.map(\.text).joined(separator: "\n")
        let detectedLanguage = detectLanguage(in: fullText)
        return OCRResult(blocks: blocks, detectedLanguage: detectedLanguage)
    }

    private func performRecognition(on image: CGImage) async throws -> [VNRecognizedTextObservation] {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    continuation.resume(throwing: OCRError.recognitionFailed(error.localizedDescription))
                    return
                }
                let observations = (request.results as? [VNRecognizedTextObservation]) ?? []
                continuation.resume(returning: observations)
            }
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            // Added in a later Vision update than this app's macOS 12.3
            // floor guarantees; guard it so we still build and run correctly
            // on the oldest supported OS.
            if #available(macOS 13.0, *) {
                request.automaticallyDetectsLanguage = true
            }

            let handler = VNImageRequestHandler(cgImage: image, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: OCRError.recognitionFailed(error.localizedDescription))
            }
        }
    }

    private func makeTextBlock(from observation: VNRecognizedTextObservation) -> OCRTextBlock? {
        guard let candidate = observation.topCandidates(1).first else { return nil }
        return OCRTextBlock(
            text: candidate.string,
            confidence: candidate.confidence,
            normalizedBoundingBox: observation.boundingBox
        )
    }

    /// `VNRecognizeTextRequest.recognitionLanguages` reflects the languages
    /// the request was *configured* to look for, not what was actually
    /// detected in the image — using it here would be a subtle bug. Actual
    /// language detection over the recognized text belongs to
    /// `NLLanguageRecognizer`.
    private func detectLanguage(in text: String) -> String? {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let recognizer = NLLanguageRecognizer()
        recognizer.processString(text)
        return recognizer.dominantLanguage?.rawValue
    }
}
