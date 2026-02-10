import Foundation
import SwiftData

@Model
final class Goal {
    enum GoalType: String, Codable, CaseIterable {
        case dailyScreenTime = "daily_screen_time"
        case dailyPickups = "daily_pickups"
        case weeklyScreenTime = "weekly_screen_time"
        case weeklyPickups = "weekly_pickups"

        var displayName: String {
            switch self {
            case .dailyScreenTime: return "Daily Screen Time"
            case .dailyPickups: return "Daily Pickups"
            case .weeklyScreenTime: return "Weekly Screen Time"
            case .weeklyPickups: return "Weekly Pickups"
            }
        }

        var unit: String {
            switch self {
            case .dailyScreenTime, .weeklyScreenTime: return "minutes"
            case .dailyPickups, .weeklyPickups: return "pickups"
            }
        }

        var icon: String {
            switch self {
            case .dailyScreenTime, .weeklyScreenTime: return "hourglass"
            case .dailyPickups, .weeklyPickups: return "hand.tap"
            }
        }
    }

    @Attribute(.unique) var typeRawValue: String
    var targetValue: Int
    var isEnabled: Bool
    var createdAt: Date

    var type: GoalType {
        get { GoalType(rawValue: typeRawValue) ?? .dailyScreenTime }
        set { typeRawValue = newValue.rawValue }
    }

    init(type: GoalType, targetValue: Int, isEnabled: Bool = true) {
        self.typeRawValue = type.rawValue
        self.targetValue = targetValue
        self.isEnabled = isEnabled
        self.createdAt = Date()
    }
}
