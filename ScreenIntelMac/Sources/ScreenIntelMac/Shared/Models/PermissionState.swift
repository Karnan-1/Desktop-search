import Foundation

/// Coarse status of the Screen Recording permission.
enum PermissionState: Equatable {
    case unknown
    case granted
    case denied
}
