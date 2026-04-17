// GymApp — DateHelpers.swift

import Foundation

nonisolated enum DateHelpers: Sendable {
    static func startOfWeek(for date: Date = Date()) -> Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return calendar.date(from: components) ?? date
    }

    static func shortWeekdaySymbols() -> [String] {
        let symbols = Calendar.current.shortWeekdaySymbols
        let firstWeekday = Calendar.current.firstWeekday - 1
        return Array(symbols[firstWeekday...]) + Array(symbols[..<firstWeekday])
    }

    static func greeting() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<18: return "Good afternoon"
        default: return "Good evening"
        }
    }

    static func computeStreak(dates: [Date]) -> Int {
        guard !dates.isEmpty else { return 0 }
        let calendar = Calendar.current
        let uniqueDays = Set(dates.map { calendar.startOfDay(for: $0) })
        let sorted = uniqueDays.sorted(by: >)
        let today = calendar.startOfDay(for: Date())

        guard let first = sorted.first,
              calendar.dateComponents([.day], from: first, to: today).day ?? 99 <= 1
        else { return 0 }

        var streak = 1
        for i in 1..<sorted.count {
            let diff = calendar.dateComponents([.day], from: sorted[i], to: sorted[i - 1]).day ?? 99
            if diff == 1 { streak += 1 }
            else { break }
        }
        return streak
    }
}
