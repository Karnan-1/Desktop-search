import Foundation

/// Loads and saves `UserPreferences` to `UserDefaults` as a single JSON blob
/// — this is a handful of scalar settings, so anything heavier would be
/// overkill.
final class PreferencesStore: ObservableObject {
    private static let defaultsKey = "com.screenintel.mac.userPreferences"

    private let defaults: UserDefaults

    @Published var preferences: UserPreferences {
        didSet { save() }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.defaultsKey),
           let decoded = try? JSONDecoder().decode(UserPreferences.self, from: data) {
            self.preferences = decoded
        } else {
            self.preferences = .default
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(preferences) else { return }
        defaults.set(data, forKey: Self.defaultsKey)
    }
}
