// GymAppTests — DateHelpersTests.swift
import Testing
import Foundation
@testable import Projeto_Estágio

struct DateHelpersTests {

    @Test func computeStreak_returnsCorrectCount_forConsecutiveDays() {
        let calendar = Calendar.current
        let today = Date()
        let dates = (0..<5).map { offset -> Date in
            calendar.date(byAdding: .day, value: -offset, to: today)!
        }
        let streak = DateHelpers.computeStreak(dates: dates)
        #expect(streak == 5)
    }

    @Test func computeStreak_stopsAtGap() {
        let calendar = Calendar.current
        let today = Date()
        let dates = [
            today,
            calendar.date(byAdding: .day, value: -1, to: today)!,
            calendar.date(byAdding: .day, value: -3, to: today)!,
            calendar.date(byAdding: .day, value: -4, to: today)!
        ]
        let streak = DateHelpers.computeStreak(dates: dates)
        #expect(streak == 2)
    }

    @Test func computeStreak_returnsZero_forEmptyList() {
        #expect(DateHelpers.computeStreak(dates: []) == 0)
    }

    @Test func computeStreak_returnsOne_forSingleDate() {
        #expect(DateHelpers.computeStreak(dates: [Date()]) == 1)
    }

    @Test func startOfWeek_isWithinCurrentWeek() {
        let start = DateHelpers.startOfWeek()
        let now = Date()
        #expect(start <= now)
        let diff = Calendar.current.dateComponents([.day], from: start, to: now).day ?? 999
        #expect(diff < 7)
    }
}
