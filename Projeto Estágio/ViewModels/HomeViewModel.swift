import Foundation
import SwiftData

@Observable @MainActor class HomeViewModel {
    var recommendedExercises: [Exercise] = []
    var categories: [ExerciseCategory] = []
    var exerciseNames: [Int: String] = [:]
    var isLoading = false
    var errorMessage: String?
    var weekSessions: Int = 0
    var currentStreak: Int = 0
    var totalKcal: Int = 0
    var routines: [WorkoutRoutine] = []
    var weeklyLogs: [WorkoutLog] = []

    var todaysLog: WorkoutLog? {
        weeklyLogs
            .filter { Calendar.current.isDateInToday($0.date) }
            .sorted { $0.date > $1.date }
            .first
    }

    func loadData(context: ModelContext) async {
        isLoading = true
        errorMessage = nil

        do {
            async let exercisesTask = WgerAPIClient.shared.fetchExercises(page: 1, language: 2)
            async let categoriesTask = WgerAPIClient.shared.fetchCategories()

            let response = try await exercisesTask
            categories = try await categoriesTask
            recommendedExercises = response.results
            resolveNames(for: response.results.map(\.id))
        } catch {
            errorMessage = error.localizedDescription
        }

        loadStats(context: context)
        loadRoutines(context: context)
        isLoading = false
    }

    private func resolveNames(for ids: [Int]) {
        guard !ids.isEmpty else { return }
        Task { @MainActor [weak self] in
            await ExerciseNameCache.shared.prefetch(ids: ids)
            var resolved: [Int: String] = [:]
            for id in ids {
                resolved[id] = await ExerciseNameCache.shared.name(for: id)
            }
            self?.exerciseNames.merge(resolved) { _, new in new }
        }
    }

    func loadRoutines(context: ModelContext) {
        let descriptor = FetchDescriptor<WorkoutRoutine>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        routines = (try? context.fetch(descriptor)) ?? []
    }

    func loadStats(context: ModelContext) {
        let startOfWeek = DateHelpers.startOfWeek()
        let descriptor = FetchDescriptor<WorkoutLog>(
            predicate: #Predicate { $0.date >= startOfWeek }
        )
        let logs = (try? context.fetch(descriptor)) ?? []
        weeklyLogs = logs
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
