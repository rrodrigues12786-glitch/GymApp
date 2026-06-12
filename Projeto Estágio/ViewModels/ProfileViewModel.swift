import Foundation
import SwiftData
import SwiftUI

@Observable @MainActor class ProfileViewModel {
    var totalWorkouts: Int = 0
    var totalExercises: Int = 0
    var currentStreak: Int = 0
    var weekSessions: Int = 0
    var weekMinutes: Int = 0
    var weekKcal: Int = 0
    var routines: [WorkoutRoutine] = []
    var achievements: [Achievement] = []
    var favourites: [SavedExercise] = []
    var profile: UserProfile?

    struct RoutineProgress: Identifiable {
        let id: String
        let name: String
        let progress: Double
        let color: Color
        let exerciseCount: Int
    }

    var routineProgress: [RoutineProgress] {
        routines.enumerated().map { index, routine in
            let colors: [Color] = [.accentRed, .accentBlue, .accentGreen, .accentGold]
            let completed = routine.exercises.filter(\.isCompleted).count
            let total = max(routine.exercises.count, 1)
            return RoutineProgress(
                id: routine.name + String(index),
                name: routine.name,
                progress: Double(completed) / Double(total),
                color: colors[index % colors.count],
                exerciseCount: routine.exercises.count
            )
        }
    }

    static let defaultAchievements: [(id: String, title: String, description: String, icon: String, threshold: Int)] = [
        ("first_blood", "First Blood", "Complete your first workout", "🎯", 1),
        ("streak_3", "3-Day Streak", "Work out 3 days in a row", "🔥", 3),
        ("week_warrior", "Week Warrior", "7-day workout streak", "🛡️", 7),
        ("grind_30", "30-Day Grind", "30-day workout streak", "⚙️", 30),
        ("century", "Century Club", "Complete 100 workouts", "🏆", 100)
    ]

    static func icon(for achievementId: String) -> String {
        defaultAchievements.first(where: { $0.id == achievementId })?.icon ?? "🏅"
    }

    static func checkAchievements(context: ModelContext) {
        let descriptor = FetchDescriptor<Achievement>()
        var existing = (try? context.fetch(descriptor)) ?? []

        if existing.isEmpty {
            for def in defaultAchievements {
                let achievement = Achievement(
                    id: def.id, title: def.title,
                    descriptionText: def.description,
                    icon: def.icon, threshold: def.threshold
                )
                context.insert(achievement)
                existing.append(achievement)
            }
        }

        let logsDescriptor = FetchDescriptor<WorkoutLog>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        let logs = (try? context.fetch(logsDescriptor)) ?? []
        let total = logs.count
        let streak = DateHelpers.computeStreak(dates: logs.map(\.date))

        for achievement in existing {
            let current: Int
            switch achievement.id {
            case "first_blood", "century": current = total
            default: current = streak
            }
            achievement.current = current
            if current >= achievement.threshold && achievement.unlockedAt == nil {
                achievement.unlockedAt = Date()
            }
        }
    }

    func loadData(context: ModelContext) {
        loadProfile(context: context)
        loadStats(context: context)
        loadRoutines(context: context)
        loadAchievements(context: context)
        loadFavourites(context: context)
    }

    /// Fetches the single user profile, creating an empty one on first launch.
    private func loadProfile(context: ModelContext) {
        let descriptor = FetchDescriptor<UserProfile>(sortBy: [SortDescriptor(\.createdAt)])
        if let existing = (try? context.fetch(descriptor))?.first {
            profile = existing
        } else {
            let newProfile = UserProfile()
            context.insert(newProfile)
            profile = newProfile
        }
    }

    func saveProfile(name: String, tagline: String, avatarImageData: Data?, context: ModelContext) {
        guard let profile else { return }
        profile.name = name.trimmingCharacters(in: .whitespaces)
        profile.tagline = tagline.trimmingCharacters(in: .whitespaces)
        profile.avatarImageData = avatarImageData
        try? context.save()
    }

    private func loadStats(context: ModelContext) {
        let allDescriptor = FetchDescriptor<WorkoutLog>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        let allLogs = (try? context.fetch(allDescriptor)) ?? []
        totalWorkouts = allLogs.count
        currentStreak = DateHelpers.computeStreak(dates: allLogs.map(\.date))

        let startOfWeek = DateHelpers.startOfWeek()
        let weekDescriptor = FetchDescriptor<WorkoutLog>(
            predicate: #Predicate { $0.date >= startOfWeek }
        )
        let weekLogs = (try? context.fetch(weekDescriptor)) ?? []
        weekSessions = weekLogs.count
        weekMinutes = weekLogs.reduce(0) { $0 + $1.durationMinutes }
        weekKcal = weekLogs.reduce(0) { $0 + $1.kcalBurned }

        let exerciseDescriptor = FetchDescriptor<SavedExercise>()
        totalExercises = (try? context.fetchCount(exerciseDescriptor)) ?? 0
    }

    func loadRoutines(context: ModelContext) {
        let descriptor = FetchDescriptor<WorkoutRoutine>(sortBy: [SortDescriptor(\.createdAt)])
        routines = (try? context.fetch(descriptor)) ?? []
    }

    private func loadAchievements(context: ModelContext) {
        let descriptor = FetchDescriptor<Achievement>()
        var existing = (try? context.fetch(descriptor)) ?? []

        if existing.isEmpty {
            for def in Self.defaultAchievements {
                let achievement = Achievement(
                    id: def.id, title: def.title,
                    descriptionText: def.description,
                    icon: def.icon, threshold: def.threshold
                )
                context.insert(achievement)
                existing.append(achievement)
            }
        }

        let allDescriptor = FetchDescriptor<WorkoutLog>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        let allLogs = (try? context.fetch(allDescriptor)) ?? []
        let total = allLogs.count
        let streak = DateHelpers.computeStreak(dates: allLogs.map(\.date))

        for achievement in existing {
            let current: Int
            switch achievement.id {
            case "first_blood", "century": current = total
            default: current = streak
            }
            achievement.current = current
            if current >= achievement.threshold && achievement.unlockedAt == nil {
                achievement.unlockedAt = Date()
            }
            let expected = Self.icon(for: achievement.id)
            if achievement.icon != expected { achievement.icon = expected }
        }

        achievements = existing.sorted { a, b in
            if a.unlockedAt != nil && b.unlockedAt == nil { return true }
            if a.unlockedAt == nil && b.unlockedAt != nil { return false }
            return a.threshold < b.threshold
        }
    }

    private func loadFavourites(context: ModelContext) {
        let descriptor = FetchDescriptor<SavedExercise>(
            predicate: #Predicate { $0.isFavourite },
            sortBy: [SortDescriptor(\.savedAt, order: .reverse)]
        )
        favourites = (try? context.fetch(descriptor)) ?? []
    }
}
