import Foundation
import SwiftData

@Model
final class DailyRecord {
    @Attribute(.unique) var date: Date
    var totalScreenTimeMinutes: Int
    var pickupCount: Int
    var lastUpdated: Date

    init(date: Date, totalScreenTimeMinutes: Int = 0, pickupCount: Int = 0) {
        self.date = Calendar.current.startOfDay(for: date)
        self.totalScreenTimeMinutes = totalScreenTimeMinutes
        self.pickupCount = pickupCount
        self.lastUpdated = Date()
    }

    var screenTimeFormatted: String {
        let hours = totalScreenTimeMinutes / 60
        let minutes = totalScreenTimeMinutes % 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }

    static var today: Date {
        Calendar.current.startOfDay(for: Date())
    }
}
