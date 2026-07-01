import AppKit
import CoreGraphics

/// Converts between AppKit's global screen coordinate space and the
/// per-display, top-left-origin point space that ScreenCaptureKit and Vision
/// expect.
///
/// AppKit screen frames live in a single global space with its origin at the
/// bottom-left of the *primary* display, y increasing upward. ScreenCaptureKit's
/// `SCStreamConfiguration.sourceRect`, by contrast, wants coordinates in
/// points, top-left-origin, local to the *specific display* being captured.
/// Getting this wrong silently captures the wrong region (or the wrong
/// display entirely) in multi-monitor setups, so this conversion is written
/// once here and reused everywhere a capture rect needs to cross that
/// boundary.
enum ScreenCoordinateConverter {
    /// Converts `globalRect` (AppKit global coordinates, bottom-left origin,
    /// points) into `screen`'s local top-left-origin point space.
    static func localTopLeftRect(fromGlobalRect globalRect: CGRect, on screen: NSScreen) -> CGRect {
        let localX = globalRect.origin.x - screen.frame.origin.x
        let localBottomLeftY = globalRect.origin.y - screen.frame.origin.y
        let localTopLeftY = screen.frame.height - localBottomLeftY - globalRect.height
        return CGRect(x: localX, y: localTopLeftY, width: globalRect.width, height: globalRect.height)
    }

    /// The `CGDirectDisplayID` backing a given `NSScreen`, needed to match it
    /// against `SCShareableContent.displays`.
    static func displayID(for screen: NSScreen) -> CGDirectDisplayID? {
        guard let number = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber else {
            return nil
        }
        return CGDirectDisplayID(number.uint32Value)
    }

    /// Pixel size to request from ScreenCaptureKit for `pointSize` on `screen`,
    /// so the capture comes back at full Retina resolution rather than
    /// downsampled to the logical point size.
    static func pixelSize(forPointSize pointSize: CGSize, on screen: NSScreen) -> CGSize {
        let scale = screen.backingScaleFactor
        return CGSize(width: pointSize.width * scale, height: pointSize.height * scale)
    }

    /// Finds the `NSScreen` whose global frame contains the given point, if any.
    static func screen(containing point: CGPoint) -> NSScreen? {
        NSScreen.screens.first { $0.frame.contains(point) }
    }
}
