import ServiceManagement

/// Registers/unregisters ScreenIntelMac as a login item via
/// `SMAppService`. This actually toggles the OS-level registration, not just
/// a `UserDefaults` flag nobody reads.
final class LaunchAtLoginManager {
    func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                if SMAppService.mainApp.status != .enabled {
                    try SMAppService.mainApp.register()
                }
            } else if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            AppLogger.settings.error("Failed to update login item registration: \(error.localizedDescription)")
        }
    }

    var isEnabled: Bool {
        SMAppService.mainApp.status == .enabled
    }
}
