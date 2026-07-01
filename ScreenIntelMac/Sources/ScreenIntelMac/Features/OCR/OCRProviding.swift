import CoreGraphics

protocol OCRProviding {
    func recognizeText(in image: CGImage) async throws -> OCRResult
}
