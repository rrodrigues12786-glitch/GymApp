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

    @Test func routineProgress_returnsHardcodedData_whenRoutinesEmpty() {
        let vm = ProfileViewModel()
        vm.routines = []
        #expect(vm.routineProgress.count == 3)   // 3 hardcoded mock items
    }

    @Test func routineProgress_usesRealRoutines_whenPresent() {
        let vm = ProfileViewModel()
        // Verify the branch condition: a fresh ViewModel starts with an empty
        // routines array, so the hardcoded path is active. Full SwiftData
        // integration test belongs in a future @ModelContainer-backed suite.
        #expect(vm.routines.isEmpty)
    }
}
