// GymApp — StatsView.swift

import SwiftUI
import SwiftData

struct StatsView: View {
    @State private var viewModel = StatsViewModel()
    @Environment(\.modelContext) private var modelContext

    private let weekdayLabels = ["Sep", "Oct", "Nov", "Dec", "Jan", "Feb", "Mar"]
    private let activeIndex = 6

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 14)

            weightSection
                .padding(.horizontal, 16)
                .padding(.bottom, 14)

            barChart
                .padding(.horizontal, 16)
                .padding(.bottom, 16)

            goalsSheet
                .frame(maxHeight: .infinity)
        }
        .background(Color.gymDarker.ignoresSafeArea())
        .task {
            viewModel.loadData(context: modelContext)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            HeaderButton(system: "chevron.left")
            Spacer()
            Text("Overall stat")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(.white)
            Spacer()
            HeaderButton(system: "ellipsis")
        }
    }

    // MARK: - Weight Section

    private var weightSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Current Weight")
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.4))
            HStack(alignment: .firstTextBaseline) {
                Text("70,2 kg")
                    .font(.system(size: 34, weight: .black))
                    .foregroundStyle(.white)
                    .kerning(-1)
                Spacer()
                HStack(spacing: 6) {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .bold))
                    Text("Weekly")
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 11)
                .padding(.vertical, 5)
                .background(Color.white.opacity(0.1), in: Capsule())
            }
        }
    }

    // MARK: - Bar Chart

    private var barChart: some View {
        HStack(alignment: .bottom, spacing: 5) {
            ForEach(0..<7, id: \.self) { index in
                BarColumn(
                    label: weekdayLabels[index],
                    heightRatio: heightRatio(for: index),
                    isActive: index == activeIndex,
                    tooltip: index == activeIndex ? "3.2%" : nil
                )
            }
        }
        .frame(height: 120)
    }

    private func heightRatio(for index: Int) -> Double {
        let ratios: [Double] = [0.35, 0.55, 0.4, 0.7, 0.5, 0.45, 0.9]
        return ratios[index]
    }

    // MARK: - Goals Sheet

    private var goalsSheet: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Workout Goals")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color.gymDark)
                Spacer()
                Text("See more →")
                    .font(.system(size: 11))
                    .foregroundStyle(Color(hex: "#999999"))
            }
            .padding(.bottom, 6)

            GoalRow(
                emoji: "💪", iconBg: .gymPastelRed,
                name: "Arm & shoulder",
                sub: "37% to goal",
                progress: 0.37, color: .gymRed
            )
            dividerLine
            GoalRow(
                emoji: "🤚", iconBg: .gymPastelBlue,
                name: "Hand grip",
                sub: "90% to goal",
                progress: 0.83, color: .gymBlue
            )
            dividerLine
            GoalRow(
                emoji: "🦵", iconBg: .gymPastelYellow,
                name: "Leg muscle",
                sub: "76% to goal",
                progress: 0.83, color: .gymGold
            )

            Spacer(minLength: 0)
        }
        .padding(EdgeInsets(top: 18, leading: 16, bottom: 16, trailing: 16))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(
            UnevenRoundedRectangle(
                topLeadingRadius: 22,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: 22
            )
            .fill(Color.white)
        )
        .padding(.bottom, -100)
    }

    private var dividerLine: some View {
        Rectangle()
            .fill(Color(hex: "#F3F3F3"))
            .frame(height: 1)
    }
}

// MARK: - Header Button

private struct HeaderButton: View {
    let system: String
    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(Color.white.opacity(0.1))
            .frame(width: 32, height: 32)
            .overlay(
                Image(systemName: system)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
            )
    }
}

// MARK: - Bar Column

private struct BarColumn: View {
    let label: String
    let heightRatio: Double
    let isActive: Bool
    let tooltip: String?

    var body: some View {
        VStack(spacing: 6) {
            ZStack(alignment: .top) {
                if let tooltip, isActive {
                    Text(tooltip)
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.gymGreen, in: Capsule())
                        .offset(y: -18)
                        .zIndex(1)
                }

                GeometryReader { geo in
                    VStack {
                        Spacer(minLength: 0)
                        UnevenRoundedRectangle(
                            topLeadingRadius: 5,
                            bottomLeadingRadius: 3,
                            bottomTrailingRadius: 3,
                            topTrailingRadius: 5
                        )
                        .fill(isActive ? Color.gymGreen : Color.white.opacity(0.12))
                        .frame(height: max(geo.size.height * heightRatio, 6))
                    }
                }
                .frame(height: 90)
            }

            Text(label)
                .font(.system(size: 9, weight: isActive ? .bold : .regular))
                .foregroundStyle(isActive ? .white : .white.opacity(0.35))
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Goal Row

private struct GoalRow: View {
    let emoji: String
    let iconBg: Color
    let name: String
    let sub: String
    let progress: Double
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 11)
                .fill(iconBg)
                .frame(width: 38, height: 38)
                .overlay(Text(emoji).font(.system(size: 18)))

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color.gymDark)
                Text(sub)
                    .font(.system(size: 10))
                    .foregroundStyle(Color(hex: "#AAAAAA"))
            }
            Spacer()
            ProgressRingView(progress: progress, color: color, size: 40, strokeWidth: 4.5, showLabel: true)
        }
        .padding(.vertical, 10)
    }
}

#Preview {
    StatsView()
        .modelContainer(for: [
            WorkoutLog.self, SavedExercise.self, Achievement.self,
            WorkoutRoutine.self, RoutineExercise.self, RecentSearch.self
        ], inMemory: true)
}
