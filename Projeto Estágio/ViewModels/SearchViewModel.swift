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
    var exerciseNames: [Int: String] = [:]
    var exerciseImages: [Int: URL] = [:]
    var muscleImages: [Int: URL] = [:]
    private var allExercises: [Exercise] = []
    private var translationsByExerciseId: [Int: String] = [:]

    func loadCategories() async {
        do {
            categories = try await WgerAPIClient.shared.fetchCategories()
        } catch {
            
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
            if allExercises.isEmpty || translationsByExerciseId.isEmpty {
                async let exercisesTask = WgerAPIClient.shared.fetchAllExercises(language: 2)
                async let translationsTask = WgerAPIClient.shared.fetchAllTranslations(language: 2)
                allExercises = try await exercisesTask
                let translations = try await translationsTask
                var map: [Int: String] = [:]
                for t in translations {
                    guard let exerciseId = t.exercise else { continue }
                    let name = t.name.trimmingCharacters(in: .whitespaces)
                    guard !name.isEmpty else { continue }
                    if map[exerciseId] == nil {
                        map[exerciseId] = name
                    }
                }
                translationsByExerciseId = map
            }
            try Task.checkCancellation()

            let needle = trimmed.lowercased()
            var matched = allExercises.filter { exercise in
                guard let name = translationsByExerciseId[exercise.id] else { return false }
                return name.lowercased().contains(needle)
            }
            if let category = selectedCategory {
                matched = matched.filter { $0.category == category }
            }
            results = matched

            for exercise in matched {
                if let name = translationsByExerciseId[exercise.id] {
                    exerciseNames[exercise.id] = name
                }
            }
        } catch is CancellationError {
            isLoading = false
            return
        } catch let urlError as URLError where urlError.code == .cancelled {
            isLoading = false
            return
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func resolveImages(for id: Int) {
        guard exerciseImages[id] == nil, muscleImages[id] == nil else { return }
        Task { [weak self] in
            let image = await ExerciseNameCache.shared.imageURL(for: id)
            let muscle = await ExerciseNameCache.shared.muscleImageURL(for: id)
            await MainActor.run { [weak self] in
                if let image { self?.exerciseImages[id] = image }
                if let muscle { self?.muscleImages[id] = muscle }
            }
        }
    }

    func resolveName(for id: Int) {
        guard exerciseNames[id] == nil else { return }
        Task { @MainActor [weak self] in
            let resolved = await ExerciseNameCache.shared.name(for: id)
            self?.exerciseNames[id] = resolved
        }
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

    func saveSearch(term: String, context: ModelContext) {
        let trimmed = term.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let descriptor = FetchDescriptor<RecentSearch>(
            predicate: #Predicate { $0.term == trimmed }
        )
        if let existing = try? context.fetch(descriptor) {
            existing.forEach { context.delete($0) }
        }

        context.insert(RecentSearch(term: trimmed))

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
