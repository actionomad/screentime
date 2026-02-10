import SwiftUI
import SwiftData

struct GoalsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var goals: [Goal]
    @State private var showingAddGoal = false

    var body: some View {
        NavigationStack {
            List {
                if goals.isEmpty {
                    emptyState
                } else {
                    ForEach(goals) { goal in
                        GoalRow(goal: goal)
                    }
                    .onDelete(perform: deleteGoals)
                }
            }
            .navigationTitle("Goals")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddGoal = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingAddGoal) {
                AddGoalView()
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Goals Set", systemImage: "target")
        } description: {
            Text("Tap + to create your first screen time goal.")
        }
    }

    private func deleteGoals(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(goals[index])
        }
        try? modelContext.save()
    }
}

private struct GoalRow: View {
    @Bindable var goal: Goal

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: goal.type.icon)
                .font(.title2)
                .foregroundStyle(.blue)
                .frame(width: 36)

            VStack(alignment: .leading, spacing: 4) {
                Text(goal.type.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)

                Text(goalDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Toggle("", isOn: $goal.isEnabled)
                .labelsHidden()
        }
        .padding(.vertical, 4)
    }

    private var goalDescription: String {
        if goal.type == .dailyScreenTime || goal.type == .weeklyScreenTime {
            let hours = goal.targetValue / 60
            let minutes = goal.targetValue % 60
            if hours > 0 {
                return "Under \(hours)h \(minutes)m"
            }
            return "Under \(minutes)m"
        }
        return "Under \(goal.targetValue) \(goal.type.unit)"
    }
}

struct AddGoalView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var selectedType: Goal.GoalType = .dailyScreenTime
    @State private var targetValue: Double = 120

    var body: some View {
        NavigationStack {
            Form {
                Section("Goal Type") {
                    Picker("Type", selection: $selectedType) {
                        ForEach(Goal.GoalType.allCases, id: \.self) { type in
                            Label(type.displayName, systemImage: type.icon)
                                .tag(type)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                Section("Target") {
                    VStack(spacing: 12) {
                        Text(targetDescription)
                            .font(.system(.title2, design: .rounded, weight: .bold))
                            .frame(maxWidth: .infinity)

                        Slider(
                            value: $targetValue,
                            in: sliderRange,
                            step: sliderStep
                        )
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("New Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveGoal()
                        dismiss()
                    }
                }
            }
            .onChange(of: selectedType) {
                targetValue = defaultValue(for: selectedType)
            }
        }
    }

    private var targetDescription: String {
        let intVal = Int(targetValue)
        if selectedType == .dailyScreenTime || selectedType == .weeklyScreenTime {
            let h = intVal / 60
            let m = intVal % 60
            return h > 0 ? "\(h)h \(m)m" : "\(m)m"
        }
        return "\(intVal) pickups"
    }

    private var sliderRange: ClosedRange<Double> {
        switch selectedType {
        case .dailyScreenTime: return 15...480
        case .weeklyScreenTime: return 60...3360
        case .dailyPickups: return 5...200
        case .weeklyPickups: return 20...1400
        }
    }

    private var sliderStep: Double {
        switch selectedType {
        case .dailyScreenTime, .weeklyScreenTime: return 15
        case .dailyPickups, .weeklyPickups: return 5
        }
    }

    private func defaultValue(for type: Goal.GoalType) -> Double {
        switch type {
        case .dailyScreenTime: return 120
        case .weeklyScreenTime: return 840
        case .dailyPickups: return 50
        case .weeklyPickups: return 350
        }
    }

    private func saveGoal() {
        let goal = Goal(type: selectedType, targetValue: Int(targetValue))
        modelContext.insert(goal)
        try? modelContext.save()
    }
}

#Preview {
    GoalsView()
        .modelContainer(for: [DailyRecord.self, Goal.self], inMemory: true)
}
