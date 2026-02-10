import Foundation
import DeviceActivity
import SwiftData

/// Monitors device activity events (screen time intervals, pickups) using the
/// DeviceActivity framework and persists them into SwiftData.
final class DeviceActivityService {
    static let shared = DeviceActivityService()

    private let deviceActivityCenter = DeviceActivityCenter()

    private init() {}

    /// Starts monitoring a daily schedule so the system delivers activity reports.
    func startMonitoring() {
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )

        do {
            try deviceActivityCenter.startMonitoring(
                .daily,
                during: schedule
            )
        } catch {
            print("Failed to start device activity monitoring: \(error)")
        }
    }

    func stopMonitoring() {
        deviceActivityCenter.stopMonitoring([.daily])
    }
}

extension DeviceActivityName {
    static let daily = Self("daily")
}
