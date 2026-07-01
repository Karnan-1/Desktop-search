import AppKit
import ScreenCaptureKit

enum ScreenCaptureError: Error, Equatable {
    case noMatchingDisplay
    case captureFailed(String)
}

/// Captures a specific screen region at full Retina pixel density via
/// ScreenCaptureKit.
final class ScreenRegionCapturer {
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

        do {
            return try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: configuration)
        } catch {
            throw ScreenCaptureError.captureFailed(error.localizedDescription)
        }
    }
}
