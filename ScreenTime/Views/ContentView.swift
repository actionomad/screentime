import SwiftUI
import SwiftData

struct ContentView: View {
    @StateObject private var screenTimeManager = ScreenTimeManager.shared

    var body: some View {
        Group {
            if screenTimeManager.isAuthorized {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
        .environmentObject(screenTimeManager)
        .onAppear {
            screenTimeManager.checkAuthorizationStatus()
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [DailyRecord.self, Goal.self], inMemory: true)
}
