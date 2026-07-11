import SwiftUI
import SwiftData

@main
struct GoalTrackerApp: App {
    private let container: ModelContainer
    @State private var aiService = LocalAIService()
    
    init() {
        do {
            let schema = Schema([
                Goal.self,
                Task.self,
                TimelineConfiguration.self
            ])
            let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            self.container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not initialize ModelContainer: \(error.localizedDescription)")
        }
    }
    
    var body: some Scene {
        WindowGroup(id: "main-dashboard") {
            ContentView()
                .frame(minWidth: 960, minHeight: 650)
        }
        .modelContainer(container)
        .environment(aiService)
        .commands {
            SidebarCommands()
        }
        
        MenuBarExtra {
            MenuBarTaskView()
        } label: {
            Image(systemName: "target")
        }
        .menuBarExtraStyle(.window)
        .modelContainer(container)
        .environment(aiService)
    }
}
