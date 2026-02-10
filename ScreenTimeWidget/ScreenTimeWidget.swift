import WidgetKit
import SwiftUI
import SwiftData

struct PickupEntry: TimelineEntry {
    let date: Date
    let pickupCount: Int
    let screenTimeMinutes: Int
    let goalTarget: Int?
}

struct ScreenTimeWidgetProvider: TimelineProvider {
    let modelContainer: ModelContainer? = {
        do {
            let schema = Schema([DailyRecord.self, Goal.self])
            let config = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                groupContainer: .identifier("group.com.screentime.app")
            )
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            return nil
        }
    }()

    func placeholder(in context: Context) -> PickupEntry {
        PickupEntry(date: Date(), pickupCount: 0, screenTimeMinutes: 0, goalTarget: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (PickupEntry) -> Void) {
        let entry = fetchCurrentEntry()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PickupEntry>) -> Void) {
        let entry = fetchCurrentEntry()
        // Refresh every 15 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    @MainActor
    private func fetchCurrentEntry() -> PickupEntry {
        guard let container = modelContainer else {
            return PickupEntry(date: Date(), pickupCount: 0, screenTimeMinutes: 0, goalTarget: nil)
        }

        let context = container.mainContext
        let startOfDay = Calendar.current.startOfDay(for: Date())

        let recordPredicate = #Predicate<DailyRecord> { $0.date == startOfDay }
        let recordDescriptor = FetchDescriptor(predicate: recordPredicate)
        let record = try? context.fetch(recordDescriptor).first

        let goalTypeRaw = Goal.GoalType.dailyPickups.rawValue
        let goalPredicate = #Predicate<Goal> {
            $0.typeRawValue == goalTypeRaw && $0.isEnabled
        }
        let goalDescriptor = FetchDescriptor(predicate: goalPredicate)
        let goal = try? context.fetch(goalDescriptor).first

        return PickupEntry(
            date: Date(),
            pickupCount: record?.pickupCount ?? 0,
            screenTimeMinutes: record?.totalScreenTimeMinutes ?? 0,
            goalTarget: goal?.targetValue
        )
    }
}

struct ScreenTimeWidgetEntryView: View {
    var entry: PickupEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            smallWidget
        case .systemMedium:
            mediumWidget
        default:
            smallWidget
        }
    }

    private var smallWidget: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "hand.tap.fill")
                    .foregroundStyle(.orange)
                Spacer()
                if let goal = entry.goalTarget {
                    Text("\(entry.pickupCount)/\(goal)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Text("\(entry.pickupCount)")
                .font(.system(.largeTitle, design: .rounded, weight: .bold))

            Text("Pickups Today")
                .font(.caption)
                .foregroundStyle(.secondary)

            if let goal = entry.goalTarget {
                ProgressView(value: min(Double(entry.pickupCount) / Double(goal), 1.0))
                    .tint(entry.pickupCount >= goal ? .red : .orange)
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var mediumWidget: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: "hand.tap.fill")
                    .foregroundStyle(.orange)

                Spacer()

                Text("\(entry.pickupCount)")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))

                Text("Pickups")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: "hourglass.circle.fill")
                    .foregroundStyle(.blue)

                Spacer()

                Text(formatMinutes(entry.screenTimeMinutes))
                    .font(.system(.title2, design: .rounded, weight: .bold))

                Text("Screen Time")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private func formatMinutes(_ minutes: Int) -> String {
        let h = minutes / 60
        let m = minutes % 60
        return h > 0 ? "\(h)h \(m)m" : "\(m)m"
    }
}

@main
struct ScreenTimeWidget: Widget {
    let kind: String = "ScreenTimeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ScreenTimeWidgetProvider()) { entry in
            ScreenTimeWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Screen Time")
        .description("Track your daily pickups and screen time.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

#Preview(as: .systemSmall) {
    ScreenTimeWidget()
} timeline: {
    PickupEntry(date: Date(), pickupCount: 23, screenTimeMinutes: 95, goalTarget: 50)
}

#Preview(as: .systemMedium) {
    ScreenTimeWidget()
} timeline: {
    PickupEntry(date: Date(), pickupCount: 23, screenTimeMinutes: 95, goalTarget: 50)
}
