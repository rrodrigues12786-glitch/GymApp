// GymApp — ExploreViewModel.swift

import Foundation

@Observable @MainActor class ExploreViewModel {
    var exercises: [Exercise] = []
    var categories: [ExerciseCategory] = []
    var selectedCategory: Int?
    var currentPage = 1
    var hasMore = true
    var isLoading = false
    var isLoadingMore = false
    var errorMessage: String?

    func loadInitial() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        currentPage = 1
        hasMore = true

        do {
            async let categoriesTask = WgerAPIClient.shared.fetchCategories()
            async let exercisesTask = WgerAPIClient.shared.fetchExercises(page: 1, language: 2)

            categories = try await categoriesTask
            let response = try await exercisesTask
            exercises = response.results
            hasMore = response.next != nil
            currentPage = 2
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func loadNextPage() async {
        guard !isLoadingMore, hasMore else { return }
        isLoadingMore = true

        do {
            let response = try await WgerAPIClient.shared.fetchExercises(page: currentPage, language: 2)
            exercises.append(contentsOf: response.results)
            hasMore = response.next != nil
            currentPage += 1
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoadingMore = false
    }

    func filterByCategory(_ id: Int?) async {
        selectedCategory = id
        currentPage = 1
        hasMore = true
        exercises = []
        isLoading = true
        errorMessage = nil

        do {
            let response = try await WgerAPIClient.shared.fetchExercises(page: 1, language: 2)
            if let id {
                exercises = response.results.filter { $0.category == id }
            } else {
                exercises = response.results
            }
            hasMore = response.next != nil
            currentPage = 2
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
