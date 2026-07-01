import AppKit
import CoreImage
import CoreMedia
import CoreVideo
import ScreenCaptureKit

enum ScreenCaptureError: Error, Equatable {
    case noMatchingDisplay
    case captureFailed(String)
}

/// Captures a specific screen region at full Retina pixel density via
/// ScreenCaptureKit.
///
/// `SCScreenshotManager`'s one-shot `captureImage` convenience API requires
/// macOS 14, which is newer than this app's floor. ScreenCaptureKit itself
/// (the framework as a whole) has been available since macOS 12.3, so this
/// captures a single frame the long way: start an `SCStream` configured to
/// the selection rect, grab the first sample buffer it delivers, then stop.
@available(macOS 12.3, *)
final class ScreenRegionCapturer: NSObject {
    private let ciContext = CIContext()
    private var stream: SCStream?
    private var continuation: CheckedContinuation<CGImage, Error>?

    /// Captures `region.globalRect` (AppKit global coordinates) from the
    /// display `region.screen` was drawn on.
    func capture(_ region: SelectedRegion) async throws -> CGImage {
        guard let displayID = ScreenCoordinateConverter.displayID(for: region.screen) else {
            throw ScreenCaptureError.noMatchingDisplay
        }

        let content: SCShareableContent
        do {
            content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
        } catch {
            throw ScreenCaptureError.captureFailed(error.localizedDescription)
        }

        guard let scDisplay = content.displays.first(where: { $0.displayID == displayID }) else {
            throw ScreenCaptureError.noMatchingDisplay
        }

        let filter = SCContentFilter(display: scDisplay, excludingWindows: [])

        let localRect = ScreenCoordinateConverter.localTopLeftRect(fromGlobalRect: region.globalRect, on: region.screen)
        let pixelSize = ScreenCoordinateConverter.pixelSize(forPointSize: region.globalRect.size, on: region.screen)

        let configuration = SCStreamConfiguration()
        configuration.sourceRect = localRect
        configuration.width = max(1, Int(pixelSize.width.rounded()))
        configuration.height = max(1, Int(pixelSize.height.rounded()))
        configuration.showsCursor = false
        configuration.queueDepth = 3
        configuration.pixelFormat = kCVPixelFormatType_32BGRA

        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation

            let stream = SCStream(filter: filter, configuration: configuration, delegate: self)
            self.stream = stream

            do {
                try stream.addStreamOutput(self, type: .screen, sampleHandlerQueue: .main)
                stream.startCapture { [weak self] error in
                    if let error {
                        self?.finish(.failure(ScreenCaptureError.captureFailed(error.localizedDescription)))
                    }
                }
            } catch {
                finish(.failure(ScreenCaptureError.captureFailed(error.localizedDescription)))
            }
        }
    }

    private func finish(_ result: Result<CGImage, Error>) {
        // The stream can keep delivering frames for a moment after the first
        // one arrives, and `stopCapture` itself is async — guard against
        // resuming (or tearing down) more than once.
        guard let continuation else { return }
        self.continuation = nil

        let activeStream = stream
        stream = nil
        activeStream?.stopCapture(completionHandler: { _ in })

        continuation.resume(with: result)
    }
}

@available(macOS 12.3, *)
extension ScreenRegionCapturer: SCStreamOutput {
    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of outputType: SCStreamOutputType) {
        guard outputType == .screen, sampleBuffer.isValid, let imageBuffer = sampleBuffer.imageBuffer else { return }
        let ciImage = CIImage(cvImageBuffer: imageBuffer)
        guard let cgImage = ciContext.createCGImage(ciImage, from: ciImage.extent) else { return }
        finish(.success(cgImage))
    }
}

@available(macOS 12.3, *)
extension ScreenRegionCapturer: SCStreamDelegate {
    func stream(_ stream: SCStream, didStopWithError error: Error) {
        finish(.failure(ScreenCaptureError.captureFailed(error.localizedDescription)))
    }
}
