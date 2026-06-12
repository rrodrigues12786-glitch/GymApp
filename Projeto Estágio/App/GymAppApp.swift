import SwiftUI
import SwiftData

@main
struct GymAppApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            SavedExercise.self,
            WorkoutRoutine.self,
            RoutineExercise.self,
            WorkoutLog.self,
            Achievement.self,
            RecentSearch.self,
            UserProfile.self
        ])
    }
}
