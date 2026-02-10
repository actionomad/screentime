import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Today", systemImage: "clock.fill")
                }

            TrendsView()
                .tabItem {
                    Label("Trends", systemImage: "chart.line.uptrend.xyaxis")
                }

            GoalsView()
                .tabItem {
                    Label("Goals", systemImage: "target")
                }
        }
    }
}

#Preview {
    MainTabView()
        .modelContainer(for: [DailyRecord.self, Goal.self], inMemory: true)
}
