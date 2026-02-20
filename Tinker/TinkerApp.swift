import SwiftUI
import SwiftData
import TinkerCore

@main
struct TinkerApp: App {
    let container: ModelContainer
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    init() {
        do {
            container = try SharedModelContainer.create()
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                ContentView()
            } else {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
                    .task {
                        DefaultPageBootstrap.ensureDefaultPage(in: container)
                    }
            }
        }
        .modelContainer(container)
    }
}
