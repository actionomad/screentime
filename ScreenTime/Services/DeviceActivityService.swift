import Foundation

/// Monitors device activity events (screen time intervals, pickups).
/// Note: Real DeviceActivity monitoring requires the Family Controls
/// entitlement, which needs an organization Apple Developer account.
/// This stub allows the app to build on personal teams.
final class DeviceActivityService {
    static let shared = DeviceActivityService()

    private init() {}

    func startMonitoring() {
        print("DeviceActivity monitoring requires Family Controls entitlement (organization account)")
    }

    func stopMonitoring() {}
}
