// GymApp — HomeViewModel.swift

import Foundation
import SwiftData

@Observable @MainActor class HomeViewModel {
    var recommendedExercises: [Exercise] = []
    var categories: [ExerciseCategory] = []
    var isLoading = false
    var errorMessage: String?
    var weekSessions: Int = 0
    var currentStreak: Int = 0
    var totalKcal: Int = 0

    func loadData(context: ModelContext) async {
        isLoading = true
        errorMessage = nil

        do {
            async let exercisesTask = WgerAPIClient.shared.fetchExercises(page: 1, language: 2)
            async let categoriesTask = WgerAPIClient.shared.fetchCategories()

            let response = try await exercisesTask
            categories = try await categoriesTask
            recommendedExercises = response.results
        } catch {
            errorMessage = error.localizedDescription
        }

        loadStats(context: context)
        isLoading = false
    }

    func loadStats(context: ModelContext) {
        let startOfWeek = DateHelpers.startOfWeek()
        let descriptor = FetchDescriptor<WorkoutLog>(
            predicate: #Predicate { $0.date >= startOfWeek }
        )
        let logs = (try? context.fetch(descriptor)) ?? []
        weekSessions = logs.count
        totalKcal = logs.reduce(0) { $0 + $1.kcalBurned }

        let allDescriptor = FetchDescriptor<WorkoutLog>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        let allLogs = (try? context.fetch(allDescriptor)) ?? []
        currentStreak = DateHelpers.computeStreak(dates: allLogs.map(\.date))
    }

    func categoryName(for id: Int) -> String {
        categories.first(where: { $0.id == id })?.name ?? "Other"
    }
}
