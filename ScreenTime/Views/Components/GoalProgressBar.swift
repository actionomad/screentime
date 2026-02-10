import SwiftUI

struct GoalProgressBar: View {
    let current: Int
    let target: Int
    let color: Color

    private var progress: Double {
        guard target > 0 else { return 0 }
        return min(Double(current) / Double(target), 1.0)
    }

    private var isOverGoal: Bool {
        current >= target
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.systemGray5))
                        .frame(height: 6)

                    Capsule()
                        .fill(isOverGoal ? Color.red.gradient : color.gradient)
                        .frame(width: geo.size.width * progress, height: 6)
                }
            }
            .frame(height: 6)

            Text(isOverGoal ? "Over goal" : "\(Int(progress * 100))% of goal")
                .font(.caption2)
                .foregroundStyle(isOverGoal ? .red : .secondary)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        GoalProgressBar(current: 45, target: 120, color: .blue)
        GoalProgressBar(current: 100, target: 120, color: .blue)
        GoalProgressBar(current: 150, target: 120, color: .blue)
    }
    .padding()
}
