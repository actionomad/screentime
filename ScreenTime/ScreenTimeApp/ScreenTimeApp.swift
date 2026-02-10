import SwiftUI
import SwiftData

@main
struct ScreenTimeApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            let schema = Schema([
                DailyRecord.self,
                Goal.self,
            ])
            let config = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                groupContainer: .identifier("group.com.screentime.app")
            )
            modelContainer = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(modelContainer)
    }
}
