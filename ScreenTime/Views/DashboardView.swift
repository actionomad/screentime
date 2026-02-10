import SwiftUI
import SwiftData
import DeviceActivity

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(
        filter: #Predicate<DailyRecord> { _ in true },
        sort: \DailyRecord.date,
        order: .reverse
    ) private var allRecords: [DailyRecord]
    @Query private var goals: [Goal]

    private var todayRecord: DailyRecord? {
        let startOfDay = Calendar.current.startOfDay(for: Date())
        return allRecords.first { Calendar.current.isDate($0.date, inSameDayAs: startOfDay) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    todayHeader

                    HStack(spacing: 16) {
                        StatCard(
                            title: "Screen Time",
                            value: todayRecord?.screenTimeFormatted ?? "0m",
                            icon: "hourglass.circle.fill",
                            color: .blue,
                            goal: goalFor(.dailyScreenTime),
                            current: todayRecord?.totalScreenTimeMinutes ?? 0
                        )

                        StatCard(
                            title: "Pickups",
                            value: "\(todayRecord?.pickupCount ?? 0)",
                            icon: "hand.tap.fill",
                            color: .orange,
                            goal: goalFor(.dailyPickups),
                            current: todayRecord?.pickupCount ?? 0
                        )
                    }
                    .padding(.horizontal)

                    weekSummarySection

                    DeviceActivityReport(.totalActivity)
                        .frame(height: 300)
                        .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Today")
            .background(Color(.systemGroupedBackground))
        }
    }

    private var todayHeader: some View {
        VStack(spacing: 4) {
            Text(Date(), format: .dateTime.weekday(.wide).month(.wide).day())
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal)
    }

    private var weekSummarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This Week")
                .font(.headline)
                .padding(.horizontal)

            let store = RecordStore(modelContext: modelContext)
            let weekRecords = store.thisWeekRecords()

            HStack(spacing: 4) {
                ForEach(last7Days(), id: \.self) { date in
                    let record = weekRecords.first {
                        Calendar.current.isDate($0.date, inSameDayAs: date)
                    }
                    DayBar(
                        date: date,
                        minutes: record?.totalScreenTimeMinutes ?? 0,
                        maxMinutes: maxScreenTime(in: weekRecords)
                    )
                }
            }
            .padding(.horizontal)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private func goalFor(_ type: Goal.GoalType) -> Goal? {
        goals.first { $0.type == type && $0.isEnabled }
    }

    private func last7Days() -> [Date] {
        (0..<7).compactMap { offset in
            Calendar.current.date(byAdding: .day, value: -6 + offset, to: Date())
                .map { Calendar.current.startOfDay(for: $0) }
        }
    }

    private func maxScreenTime(in records: [DailyRecord]) -> Int {
        max(records.map(\.totalScreenTimeMinutes).max() ?? 1, 1)
    }
}

extension DeviceActivityReport.Context {
    static let totalActivity = Self("Total Activity")
}

// MARK: - Subviews

private struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let goal: Goal?
    let current: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Text(value)
                .font(.system(.title, design: .rounded, weight: .bold))

            if let goal = goal {
                GoalProgressBar(current: current, target: goal.targetValue, color: color)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct DayBar: View {
    let date: Date
    let minutes: Int
    let maxMinutes: Int

    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }

    var body: some View {
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 4)
                .fill(isToday ? Color.blue.gradient : Color.blue.opacity(0.3).gradient)
                .frame(height: max(CGFloat(minutes) / CGFloat(maxMinutes) * 80, 4))

            Text(date, format: .dateTime.weekday(.narrow))
                .font(.caption2)
                .foregroundStyle(isToday ? .primary : .secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    DashboardView()
        .modelContainer(for: [DailyRecord.self, Goal.self], inMemory: true)
}
