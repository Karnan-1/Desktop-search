import AppKit
import CoreGraphics
import Foundation

/// Saves capture preview PNGs under
/// `~/Library/Application Support/<bundle-id>/Previews/`, only ever called
/// when the user has opted in to "retain captured images".
final class PreviewImageStore {
    private let directoryURL: URL

    init(bundleIdentifier: String = Bundle.main.bundleIdentifier ?? "com.screenintel.mac") {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        directoryURL = appSupport
            .appendingPathComponent(bundleIdentifier, isDirectory: true)
            .appendingPathComponent("Previews", isDirectory: true)
        try? FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
    }

    /// Saves `image` as a PNG and returns the filename (relative to the
    /// Previews directory) to store on the `CaptureRecord`, or `nil` if
    /// writing failed.
    func savePreview(_ image: CGImage, id: UUID) -> String? {
        let filename = "\(id.uuidString).png"
        let fileURL = directoryURL.appendingPathComponent(filename)
        let bitmapRep = NSBitmapImageRep(cgImage: image)
        guard let data = bitmapRep.representation(using: .png, properties: [:]) else { return nil }

        do {
            try data.write(to: fileURL)
            return filename
        } catch {
            AppLogger.history.error("Failed to save preview image: \(error.localizedDescription)")
            return nil
        }
    }

    func url(forRelativePath path: String) -> URL {
        directoryURL.appendingPathComponent(path)
    }

    func deletePreview(atRelativePath path: String) {
        try? FileManager.default.removeItem(at: url(forRelativePath: path))
    }
}
