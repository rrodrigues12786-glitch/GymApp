import Foundation
import SwiftUI

@Observable @MainActor
final class BuildRoutineViewModel {
    var routineName: String = ""
    var selectedColorHex: String = "#E84C3D"

    var allExercises: [Exercise] = []
    var exerciseNames: [Int: String] = [:]
    var searchQuery: String = ""
    var selectedCategoryId: Int?
    var categories: [ExerciseCategory] = []
    var currentPage = 1
    var hasMore = true
    var isLoading = false
    var isLoadingMore = false
    var errorMessage: String?

    struct RoutineItem: Identifiable {
        let id = UUID()
        let exercise: Exercise
        var name: String
        var sets: Int = 3
        var reps: Int = 10
        var weight: Double = 0
    }

    var selectedItems: [RoutineItem] = []

    var canSave: Bool {
        !routineName.trimmingCharacters(in: .whitespaces).isEmpty && !selectedItems.isEmpty
    }

    var filteredExercises: [Exercise] {
        var result = allExercises
        if let categoryId = selectedCategoryId {
            result = result.filter { $0.category == categoryId }
        }
        let trimmed = searchQuery.trimmingCharacters(in: .whitespaces).lowercased()
        if !trimmed.isEmpty {
            result = result.filter { exercise in
                let name = exerciseNames[exercise.id] ?? "Exercise #\(exercise.id)"
                return name.lowercased().contains(trimmed)
            }
        }
        return result
    }

    func isAdded(_ exerciseId: Int) -> Bool {
        selectedItems.contains { $0.exercise.id == exerciseId }
    }

    func loadInitial() async {
        guard !isLoading, allExercises.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        currentPage = 1
        hasMore = true

        do {
            async let categoriesTask = WgerAPIClient.shared.fetchCategories()
            async let exercisesTask = WgerAPIClient.shared.fetchExercises(page: 1, language: 2)
            categories = try await categoriesTask
            let response = try await exercisesTask
            allExercises = response.results
            hasMore = response.next != nil
            currentPage = 2
            await prefetchNames(for: response.results.map(\.id))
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
            allExercises.append(contentsOf: response.results)
            hasMore = response.next != nil
            currentPage += 1
            await prefetchNames(for: response.results.map(\.id))
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoadingMore = false
    }

    func addExercise(_ exercise: Exercise) async {
        guard !isAdded(exercise.id) else { return }
        let resolved: String
        if let cached = exerciseNames[exercise.id] {
            resolved = cached
        } else {
            resolved = await ExerciseNameCache.shared.name(for: exercise.id)
        }
        exerciseNames[exercise.id] = resolved
        selectedItems.append(RoutineItem(exercise: exercise, name: resolved))
    }

    func removeExercise(at offsets: IndexSet) {
        selectedItems.remove(atOffsets: offsets)
    }

    func removeExercise(id: UUID) {
        selectedItems.removeAll { $0.id == id }
    }

    func moveExercise(from source: IndexSet, to destination: Int) {
        selectedItems.move(fromOffsets: source, toOffset: destination)
    }

    private func prefetchNames(for ids: [Int]) async {
        let missing = ids.filter { exerciseNames[$0] == nil }
        guard !missing.isEmpty else { return }
        await withTaskGroup(of: (Int, String).self) { group in
            for id in missing.prefix(20) {
                group.addTask {
                    let name = await ExerciseNameCache.shared.name(for: id)
                    return (id, name)
                }
            }
            for await (id, name) in group {
                exerciseNames[id] = name
            }
        }
    }
}
