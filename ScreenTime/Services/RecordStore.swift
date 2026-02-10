import Foundation
import SwiftData

/// Convenience helpers for querying and upserting DailyRecord entries.
@MainActor
final class RecordStore {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Queries

    func todayRecord() -> DailyRecord? {
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let predicate = #Predicate<DailyRecord> { $0.date == startOfDay }
        let descriptor = FetchDescriptor(predicate: predicate)
        return try? modelContext.fetch(descriptor).first
    }

    func records(for range: ClosedRange<Date>) -> [DailyRecord] {
        let start = range.lowerBound
        let end = range.upperBound
        let predicate = #Predicate<DailyRecord> {
            $0.date >= start && $0.date <= end
        }
        let descriptor = FetchDescriptor(
            predicate: predicate,
            sortBy: [SortDescriptor(\.date)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func lastNDays(_ n: Int) -> [DailyRecord] {
        let end = Calendar.current.startOfDay(for: Date())
        guard let start = Calendar.current.date(byAdding: .day, value: -(n - 1), to: end) else {
            return []
        }
        return records(for: start...end)
    }

    func thisWeekRecords() -> [DailyRecord] {
        lastNDays(7)
    }

    // MARK: - Mutations

    func upsertToday(screenTimeMinutes: Int? = nil, pickupCount: Int? = nil) {
        if let record = todayRecord() {
            if let st = screenTimeMinutes { record.totalScreenTimeMinutes = st }
            if let pc = pickupCount { record.pickupCount = pc }
            record.lastUpdated = Date()
        } else {
            let record = DailyRecord(
                date: Date(),
                totalScreenTimeMinutes: screenTimeMinutes ?? 0,
                pickupCount: pickupCount ?? 0
            )
            modelContext.insert(record)
        }
        try? modelContext.save()
    }

    // MARK: - Aggregations

    func weeklyScreenTimeMinutes() -> Int {
        thisWeekRecords().reduce(0) { $0 + $1.totalScreenTimeMinutes }
    }

    func weeklyPickupCount() -> Int {
        thisWeekRecords().reduce(0) { $0 + $1.pickupCount }
    }

    func averageDailyScreenTime(days: Int = 7) -> Int {
        let records = lastNDays(days)
        guard !records.isEmpty else { return 0 }
        let total = records.reduce(0) { $0 + $1.totalScreenTimeMinutes }
        return total / records.count
    }

    func averageDailyPickups(days: Int = 7) -> Int {
        let records = lastNDays(days)
        guard !records.isEmpty else { return 0 }
        let total = records.reduce(0) { $0 + $1.pickupCount }
        return total / records.count
    }
}
