// GymAppTests — StatsViewModelTests.swift
import Testing
import Foundation
@testable import Projeto_Estágio

@MainActor
struct StatsViewModelTests {

    @Test func totalSessions_equalsLogCount() {
        let vm = StatsViewModel()
        vm.weeklyLogs = [
            WorkoutLog(date: Date(), durationMinutes: 30, kcalBurned: 200, routineName: "Push"),
            WorkoutLog(date: Date(), durationMinutes: 45, kcalBurned: 300, routineName: "Pull")
        ]
        #expect(vm.totalSessions == 2)
    }

    @Test func totalMinutes_sumsAllLogs() {
        let vm = StatsViewModel()
        vm.weeklyLogs = [
            WorkoutLog(date: Date(), durationMinutes: 30, kcalBurned: 0, routineName: "A"),
            WorkoutLog(date: Date(), durationMinutes: 45, kcalBurned: 0, routineName: "B")
        ]
        #expect(vm.totalMinutes == 75)
    }

    @Test func totalKcal_sumsAllLogs() {
        let vm = StatsViewModel()
        vm.weeklyLogs = [
            WorkoutLog(date: Date(), durationMinutes: 0, kcalBurned: 200, routineName: "A"),
            WorkoutLog(date: Date(), durationMinutes: 0, kcalBurned: 350, routineName: "B")
        ]
        #expect(vm.totalKcal == 550)
    }

    @Test func maxDailyMinutes_returnsMaxOfDailyArray() {
        let vm = StatsViewModel()
        vm.dailyMinutes = [0, 30, 90, 45, 0, 60, 0]
        #expect(vm.maxDailyMinutes == 90)
    }

    @Test func maxDailyMinutes_returnsZero_whenAllZero() {
        // The current implementation returns dailyMinutes.max() ?? 1.
        // For a 7-element all-zero array, max() returns 0 (not nil), so the
        // result is 0 — chart code must already guard against that.
        let vm = StatsViewModel()
        vm.dailyMinutes = [0, 0, 0, 0, 0, 0, 0]
        #expect(vm.maxDailyMinutes == 0)
    }

    @Test func categoryProgress_countsByKeyword() {
        let vm = StatsViewModel()
        vm.weeklyLogs = [
            WorkoutLog(date: Date(), durationMinutes: 0, kcalBurned: 0, routineName: "Leg day"),
            WorkoutLog(date: Date(), durationMinutes: 0, kcalBurned: 0, routineName: "Leg extension"),
            WorkoutLog(date: Date(), durationMinutes: 0, kcalBurned: 0, routineName: "Push day")
        ]
        let leg = vm.categoryProgress.first(where: { $0.id == "leg" })
        #expect(leg != nil)
        #expect(abs((leg?.progress ?? 0) - 2.0 / 3.0) < 0.0001)
    }

    @Test func categoryProgress_capsAtOne() {
        let vm = StatsViewModel()
        vm.weeklyLogs = (0..<5).map { _ in
            WorkoutLog(date: Date(), durationMinutes: 0, kcalBurned: 0, routineName: "Leg press")
        }
        let leg = vm.categoryProgress.first(where: { $0.id == "leg" })
        #expect((leg?.progress ?? 0) <= 1.0)
    }
}
