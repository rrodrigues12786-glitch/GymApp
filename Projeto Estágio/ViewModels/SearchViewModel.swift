// GymApp — SearchViewModel.swift

import Foundation
import SwiftData

@Observable @MainActor class SearchViewModel {
    var query: String = ""
    var results: [Exercise] = []
    var categories: [ExerciseCategory] = []
    var selectedCategory: Int?
    var recentSearches: [RecentSearch] = []
    var isLoading = false
    var errorMessage: String?

    func loadCategories() async {
        do {
            categories = try await WgerAPIClient.shared.fetchCategories()
        } catch {
            // Non-critical, filter chips just won't show
        }
    }

    func search() async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            results = []
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            let response = try await WgerAPIClient.shared.fetchExercises(page: 1, language: 2)
            results = response.results
            if let category = selectedCategory {
                results = results.filter { $0.category == category }
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func saveSearch(term: String, context: ModelContext) {
        let trimmed = term.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        // Remove duplicate
        let descriptor = FetchDescriptor<RecentSearch>(
            predicate: #Predicate { $0.term == trimmed }
        )
        if let existing = try? context.fetch(descriptor) {
            existing.forEach { context.delete($0) }
        }

        context.insert(RecentSearch(term: trimmed))

        // Keep only 10 recent searches
        let allDescriptor = FetchDescriptor<RecentSearch>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        if let all = try? context.fetch(allDescriptor), all.count > 10 {
            for search in all.dropFirst(10) {
                context.delete(search)
            }
        }
    }

    func loadRecentSearches(context: ModelContext) {
        let descriptor = FetchDescriptor<RecentSearch>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        recentSearches = (try? context.fetch(descriptor)) ?? []
    }

    func deleteRecentSearch(_ search: RecentSearch, context: ModelContext) {
        context.delete(search)
        loadRecentSearches(context: context)
    }
}
