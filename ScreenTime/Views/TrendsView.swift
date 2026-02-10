import SwiftUI
import SwiftData
import Charts

struct TrendsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedRange: TimeRange = .week
    @State private var selectedMetric: Metric = .screenTime

    enum TimeRange: String, CaseIterable {
        case week = "7D"
        case twoWeeks = "14D"
        case month = "30D"

        var days: Int {
            switch self {
            case .week: return 7
            case .twoWeeks: return 14
            case .month: return 30
            }
        }
    }

    enum Metric: String, CaseIterable {
        case screenTime = "Screen Time"
        case pickups = "Pickups"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    rangePicker
                    metricPicker
                    chartSection
                    statsSection
                }
                .padding(.vertical)
            }
            .navigationTitle("Trends")
            .background(Color(.systemGroupedBackground))
        }
    }

    private var rangePicker: some View {
        Picker("Time Range", selection: $selectedRange) {
            ForEach(TimeRange.allCases, id: \.self) { range in
                Text(range.rawValue).tag(range)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
    }

    private var metricPicker: some View {
        Picker("Metric", selection: $selectedMetric) {
            ForEach(Metric.allCases, id: \.self) { metric in
                Text(metric.rawValue).tag(metric)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
    }

    private var chartSection: some View {
        let store = RecordStore(modelContext: modelContext)
        let records = store.lastNDays(selectedRange.days)

        return VStack(alignment: .leading, spacing: 12) {
            Text(selectedMetric.rawValue)
                .font(.headline)

            Chart(records) { record in
                BarMark(
                    x: .value("Date", record.date, unit: .day),
                    y: .value(
                        selectedMetric.rawValue,
                        selectedMetric == .screenTime
                            ? record.totalScreenTimeMinutes
                            : record.pickupCount
                    )
                )
                .foregroundStyle(
                    selectedMetric == .screenTime
                        ? Color.blue.gradient
                        : Color.orange.gradient
                )
                .cornerRadius(4)
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { value in
                    AxisValueLabel(format: .dateTime.weekday(.narrow))
                    AxisGridLine()
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    if selectedMetric == .screenTime {
                        AxisValueLabel {
                            if let mins = value.as(Int.self) {
                                Text("\(mins / 60)h")
                            }
                        }
                    } else {
                        AxisValueLabel()
                    }
                    AxisGridLine()
                }
            }
            .frame(height: 220)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private var statsSection: some View {
        let store = RecordStore(modelContext: modelContext)
        let records = store.lastNDays(selectedRange.days)
        let totalMinutes = records.reduce(0) { $0 + $1.totalScreenTimeMinutes }
        let totalPickups = records.reduce(0) { $0 + $1.pickupCount }
        let avgMinutes = records.isEmpty ? 0 : totalMinutes / records.count
        let avgPickups = records.isEmpty ? 0 : totalPickups / records.count

        return VStack(alignment: .leading, spacing: 12) {
            Text("Summary")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                SummaryItem(
                    title: "Avg. Screen Time",
                    value: formatMinutes(avgMinutes),
                    icon: "hourglass"
                )
                SummaryItem(
                    title: "Avg. Pickups",
                    value: "\(avgPickups)",
                    icon: "hand.tap"
                )
                SummaryItem(
                    title: "Total Screen Time",
                    value: formatMinutes(totalMinutes),
                    icon: "clock"
                )
                SummaryItem(
                    title: "Total Pickups",
                    value: "\(totalPickups)",
                    icon: "arrow.up.circle"
                )
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private func formatMinutes(_ minutes: Int) -> String {
        let h = minutes / 60
        let m = minutes % 60
        return h > 0 ? "\(h)h \(m)m" : "\(m)m"
    }
}

private struct SummaryItem: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(.title3, design: .rounded, weight: .semibold))
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    TrendsView()
        .modelContainer(for: [DailyRecord.self, Goal.self], inMemory: true)
}
