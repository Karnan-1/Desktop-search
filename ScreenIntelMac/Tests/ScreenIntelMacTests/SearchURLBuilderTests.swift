import XCTest
@testable import ScreenIntelMac

final class SearchURLBuilderTests: XCTestCase {
    func testGoogleSearchURLEncodesQuery() throws {
        let url = try XCTUnwrap(SearchURLBuilder.googleSearchURL(for: "hello world"))
        XCTAssertEqual(url.scheme, "https")
        XCTAssertEqual(url.host, "www.google.com")
        XCTAssertEqual(url.path, "/search")

        let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
        let queryItem = try XCTUnwrap(components.queryItems?.first(where: { $0.name == "q" }))
        XCTAssertEqual(queryItem.value, "hello world")
    }

    func testGoogleSearchURLHandlesSpecialCharacters() throws {
        let text = "C++ & Swift/Obj-C? 100%"
        let url = try XCTUnwrap(SearchURLBuilder.googleSearchURL(for: text))

        let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
        let queryItem = try XCTUnwrap(components.queryItems?.first(where: { $0.name == "q" }))
        XCTAssertEqual(queryItem.value, text)
    }

    func testGoogleSearchURLHandlesEmptyText() throws {
        let url = try XCTUnwrap(SearchURLBuilder.googleSearchURL(for: ""))
        let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
        let queryItem = try XCTUnwrap(components.queryItems?.first(where: { $0.name == "q" }))
        XCTAssertEqual(queryItem.value, "")
    }

    func testGoogleLensImageSearchURLEmbedsSourceURL() throws {
        let imageURL = try XCTUnwrap(URL(string: "https://example.com/image.png"))
        let url = try XCTUnwrap(SearchURLBuilder.googleLensImageSearchURL(for: imageURL))

        XCTAssertEqual(url.host, "lens.google.com")
        XCTAssertEqual(url.path, "/uploadbyurl")

        let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
        let queryItem = try XCTUnwrap(components.queryItems?.first(where: { $0.name == "url" }))
        XCTAssertEqual(queryItem.value, imageURL.absoluteString)
    }
}
