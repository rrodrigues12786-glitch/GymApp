// GymApp — ProfileViewModel.swift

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

    struct RoutineProgress: Identifiable {
        let id: String
        let name: String
        let progress: Double
        let color: Color
        let exerciseCount: Int
    }

    var routineProgress: [RoutineProgress] {
        if routines.isEmpty {
            return [
                RoutineProgress(id: "a", name: "Workout A — Push", progress: 0.65, color: .accentRed, exerciseCount: 6),
                RoutineProgress(id: "b", name: "Workout B — Pull", progress: 0.80, color: .accentBlue, exerciseCount: 5),
                RoutineProgress(id: "c", name: "Workout C — Legs", progress: 0.40, color: .accentGreen, exerciseCount: 7)
            ]
        }
        return routines.enumerated().map { index, routine in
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
        ("first_blood", "First Blood", "Complete your first workout", "🥊", 1),
        ("streak_3", "3-Day Streak", "Work out 3 days in a row", "🔥", 3),
        ("week_warrior", "Week Warrior", "7-day workout streak", "⚔️", 7),
        ("grind_30", "30-Day Grind", "30-day workout streak", "💪", 30),
        ("century", "Century Club", "Complete 100 workouts", "🏆", 100)
    ]

    func loadData(context: ModelContext) {
        loadStats(context: context)
        loadRoutines(context: context)
        loadAchievements(context: context)
        loadFavourites(context: context)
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

    private func loadRoutines(context: ModelContext) {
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
