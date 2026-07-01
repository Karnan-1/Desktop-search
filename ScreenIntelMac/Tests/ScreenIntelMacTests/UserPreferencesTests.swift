import XCTest
@testable import ScreenIntelMac

final class UserPreferencesTests: XCTestCase {
    func testDefaultShortcutIsCommandShiftTwo() {
        let binding = ShortcutBinding.defaultCaptureShortcut
        XCTAssertEqual(binding.keyCode, 0x13)
        XCTAssertEqual(binding.modifierFlags, 0x0100 | 0x0200)
    }

    func testUserPreferencesRoundTripsThroughJSON() throws {
        let original = UserPreferences(
            targetLanguageCode: "fr",
            launchAtLogin: true,
            saveHistory: false,
            retainCapturedImages: false,
            captureShortcut: .defaultCaptureShortcut,
            deepLAPIKey: "test-key"
        )

        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(UserPreferences.self, from: data)

        XCTAssertEqual(decoded, original)
    }

    func testDefaultPreferencesSaveHistoryIsOnByDefault() {
        XCTAssertTrue(UserPreferences.default.saveHistory)
        XCTAssertFalse(UserPreferences.default.retainCapturedImages)
    }
}
