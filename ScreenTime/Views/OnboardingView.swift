import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var screenTimeManager: ScreenTimeManager

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Image(systemName: "hourglass.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.blue.gradient)

            VStack(spacing: 12) {
                Text("ScreenTime Tracker")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Track your phone usage, set goals, and build better habits.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            VStack(spacing: 16) {
                FeatureRow(
                    icon: "chart.bar.fill",
                    title: "Track Screen Time",
                    description: "See how much time you spend on your phone each day"
                )
                FeatureRow(
                    icon: "hand.tap.fill",
                    title: "Monitor Pickups",
                    description: "Track how often you reach for your device"
                )
                FeatureRow(
                    icon: "target",
                    title: "Set Goals",
                    description: "Create daily and weekly targets to reduce usage"
                )
            }
            .padding(.horizontal, 24)

            Spacer()

            VStack(spacing: 12) {
                Button {
                    Task {
                        await screenTimeManager.requestAuthorization()
                    }
                } label: {
                    Text("Get Started")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.blue.gradient)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                Text("Screen Time access is required to track your usage.")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)

            if let error = screenTimeManager.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.bottom)
            }
        }
    }
}

private struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.blue)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }
}

#Preview {
    OnboardingView()
        .environmentObject(ScreenTimeManager.shared)
}
