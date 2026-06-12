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
    var exerciseNames: [Int: String] = [:]
    var exerciseImages: [Int: URL] = [:]
    var muscleImages: [Int: URL] = [:]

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
            resolveNames(for: response.results.map(\.id))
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
            resolveNames(for: response.results.map(\.id))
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
            resolveNames(for: exercises.map(\.id))
        } catch {
            errorMessage = error.localizedDescription
        }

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

    func updateName(_ name: String, for id: Int) {
        exerciseNames[id] = name
    }

    func resolveName(for id: Int) {
        guard exerciseNames[id] == nil else { return }
        Task { [weak self] in
            let resolved = await ExerciseNameCache.shared.name(for: id)
            await MainActor.run { [weak self] in
                self?.exerciseNames[id] = resolved
            }
        }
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
}
