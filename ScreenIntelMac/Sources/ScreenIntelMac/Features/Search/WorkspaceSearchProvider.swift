import AppKit
import Foundation

/// Hands recognized text (or, in the future, an image URL) off to the
/// user's default browser via `NSWorkspace`.
final class WorkspaceSearchProvider: SearchProviding {
    func searchText(_ text: String) {
        guard let url = SearchURLBuilder.googleSearchURL(for: text) else {
            AppLogger.search.error("Failed to build a Google search URL for recognized text.")
            return
        }
        NSWorkspace.shared.open(url)
    }

    func searchImage(_ imageURL: URL) {
        guard let url = SearchURLBuilder.googleLensImageSearchURL(for: imageURL) else {
            AppLogger.search.error("Failed to build a Google Lens image-search URL.")
            return
        }
        NSWorkspace.shared.open(url)
    }
}
