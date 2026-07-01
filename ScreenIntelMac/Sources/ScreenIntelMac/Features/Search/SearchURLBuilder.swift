import Foundation

/// Pure URL-construction logic, kept free of `NSWorkspace` so it's directly
/// unit-testable without launching a browser.
enum SearchURLBuilder {
    private static let googleSearchBase = "https://www.google.com/search"
    private static let googleLensUploadBase = "https://lens.google.com/uploadbyurl"

    /// Builds a Google web search URL for arbitrary recognized text.
    static func googleSearchURL(for text: String) -> URL? {
        var components = URLComponents(string: googleSearchBase)
        components?.queryItems = [URLQueryItem(name: "q", value: text)]
        return components?.url
    }

    /// Builds a Google Lens "search by image URL" handoff link. Requires a
    /// publicly reachable image URL, which v1 doesn't produce locally — this
    /// exists for a future image-search path.
    static func googleLensImageSearchURL(for imageURL: URL) -> URL? {
        var components = URLComponents(string: googleLensUploadBase)
        components?.queryItems = [URLQueryItem(name: "url", value: imageURL.absoluteString)]
        return components?.url
    }
}
