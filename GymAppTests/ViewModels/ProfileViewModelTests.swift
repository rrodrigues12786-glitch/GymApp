// GymAppTests — ProfileViewModelTests.swift
import Testing
import Foundation
@testable import Projeto_Estágio

@MainActor
struct ProfileViewModelTests {

    @Test func defaultAchievements_containsExpectedIds() {
        let ids = ProfileViewModel.defaultAchievements.map(\.id)
        #expect(ids.contains("first_blood"))
        #expect(ids.contains("week_warrior"))
        #expect(ids.contains("century"))
    }

    @Test func icon_returnsCorrectEmoji() {
        #expect(ProfileViewModel.icon(for: "first_blood") == "🎯")
        #expect(ProfileViewModel.icon(for: "week_warrior") == "🛡️")
        #expect(ProfileViewModel.icon(for: "nonexistent") == "🏅")
    }

    @Test func routineProgress_isEmpty_whenNoRoutines() {
        let vm = ProfileViewModel()
        vm.routines = []
        #expect(vm.routineProgress.isEmpty)
    }

    @Test func routineProgress_reflectsRoutines_whenPresent() {
        let vm = ProfileViewModel()
        vm.routines = [
            WorkoutRoutine(name: "Push", colorHex: "#E84C3D", exercises: [
                RoutineExercise(exerciseBaseId: 1, exerciseName: "Bench", isCompleted: true),
                RoutineExercise(exerciseBaseId: 2, exerciseName: "Dips", isCompleted: false)
            ])
        ]
        let progress = vm.routineProgress
        #expect(progress.count == 1)
        #expect(progress.first?.name == "Push")
        #expect(progress.first?.exerciseCount == 2)
        #expect(abs((progress.first?.progress ?? 0) - 0.5) < 0.0001)   // 1 of 2 completed
    }
}
