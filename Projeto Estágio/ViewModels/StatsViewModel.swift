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

    private static let weightKey = "currentWeightKg"

    var currentWeightKg: Double {
        didSet { UserDefaults.standard.set(currentWeightKg, forKey: Self.weightKey) }
    }

    init() {
        let stored = UserDefaults.standard.object(forKey: Self.weightKey) as? Double
        self.currentWeightKg = stored ?? 70.0
    }

    var totalSessions: Int { weeklyLogs.count }
    var totalMinutes: Int { weeklyLogs.reduce(0) { $0 + $1.durationMinutes } }
    var totalKcal: Int { weeklyLogs.reduce(0) { $0 + $1.kcalBurned } }

    var maxDailyMinutes: Int { dailyMinutes.max() ?? 1 }

    struct CategoryGoal: Identifiable {
        let id: String
        let name: String
        let sub: String
        let emoji: String
        let iconBg: Color
        let progress: Double
        let color: Color
    }

    var categoryProgress: [CategoryGoal] {
        let pairs: [(id: String, name: String, keyword: String, emoji: String, iconBg: Color, color: Color)] = [
            ("strength", "Strength", "strength", "💪", .gymPastelRed, .gymRed),
            ("cardio", "Cardio", "cardio", "🏃", .gymPastelBlue, .gymBlue),
            ("leg", "Leg muscle", "leg", "🦵", .gymPastelYellow, .gymGold),
            ("arm", "Arm & shoulder", "arm", "🤚", .gymPastelGreen, .gymGreen)
        ]
        return pairs.map { pair in
            let count = weeklyLogs.filter {
                $0.routineName.lowercased().contains(pair.keyword)
            }.count
            let progress = min(Double(count) / 3.0, 1.0)
            return CategoryGoal(
                id: pair.id,
                name: pair.name,
                sub: "\(count)/3 this week",
                emoji: pair.emoji,
                iconBg: pair.iconBg,
                progress: progress,
                color: pair.color
            )
        }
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
