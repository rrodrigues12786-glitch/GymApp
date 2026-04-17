// GymApp — StatsViewModel.swift

import Foundation
import SwiftUI
import SwiftData

nonisolated enum StatsPeriod: String, CaseIterable, Sendable {
    case week = "This Week"
    case month = "Month"
    case year = "Year"
}

@Observable @MainActor class StatsViewModel {
    var weeklyLogs: [WorkoutLog] = []
    var selectedPeriod: StatsPeriod = .week
    var dailyMinutes: [Int] = Array(repeating: 0, count: 7)

    var totalSessions: Int { weeklyLogs.count }
    var totalMinutes: Int { weeklyLogs.reduce(0) { $0 + $1.durationMinutes } }
    var totalKcal: Int { weeklyLogs.reduce(0) { $0 + $1.kcalBurned } }

    var maxDailyMinutes: Int { dailyMinutes.max() ?? 1 }

    struct CategoryGoal: Identifiable {
        let id: String
        let name: String
        let progress: Double
        let color: Color
    }

    var categoryProgress: [CategoryGoal] {
        [
            CategoryGoal(id: "strength", name: "Strength", progress: 0.75, color: .accentRed),
            CategoryGoal(id: "cardio", name: "Cardio", progress: 0.45, color: .accentBlue),
            CategoryGoal(id: "flexibility", name: "Flexibility", progress: 0.30, color: .accentGreen),
            CategoryGoal(id: "endurance", name: "Endurance", progress: 0.60, color: .accentGold)
        ]
    }

    func loadData(context: ModelContext) {
        let startDate: Date
        let calendar = Calendar.current

        switch selectedPeriod {
        case .week:
            startDate = DateHelpers.startOfWeek()
        case .month:
            startDate = calendar.date(byAdding: .month, value: -1, to: Date()) ?? Date()
        case .year:
            startDate = calendar.date(byAdding: .year, value: -1, to: Date()) ?? Date()
        }

        let descriptor = FetchDescriptor<WorkoutLog>(
            predicate: #Predicate { $0.date >= startDate },
            sortBy: [SortDescriptor(\.date)]
        )
        weeklyLogs = (try? context.fetch(descriptor)) ?? []

        computeDailyMinutes()
    }

    private func computeDailyMinutes() {
        var daily = Array(repeating: 0, count: 7)
        let calendar = Calendar.current
        let startOfWeek = DateHelpers.startOfWeek()

        for log in weeklyLogs {
            let dayIndex = calendar.dateComponents([.day], from: startOfWeek, to: log.date).day ?? 0
            if dayIndex >= 0 && dayIndex < 7 {
                daily[dayIndex] += log.durationMinutes
            }
        }
        dailyMinutes = daily
    }
}
