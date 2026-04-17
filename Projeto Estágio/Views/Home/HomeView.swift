// GymApp — HomeView.swift

import SwiftUI
import SwiftData

struct HomeView: View {
    @State private var viewModel = HomeViewModel()
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                HomeHeader(notifications: 3)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 0)

                WorkoutProgressCard(
                    exercisesLeft: max(12 - viewModel.weekSessions, 0),
                    progress: 0.80
                )
                .padding(.horizontal, 14)

                VStack(spacing: 10) {
                    SectionHeader(title: "Today's Activity", action: "Edit ✏️")
                    TodaysActivityCard()
                        .padding(.horizontal, 14)
                }

                VStack(spacing: 10) {
                    SectionHeader(title: "Overall Status", action: "See more →")
                    HStack(spacing: 8) {
                        OverallStatusCard(
                            icon: "🔥", iconBg: .gymPastelRed,
                            label: "Streak", value: "\(viewModel.currentStreak) d",
                            delta: "+12%", progress: 0.6, ringColor: .gymRed
                        )
                        OverallStatusCard(
                            icon: "⚡", iconBg: .gymPastelYellow,
                            label: "Kcal", value: "\(viewModel.totalKcal)",
                            delta: "+2.8%", progress: 0.75, ringColor: .gymGold
                        )
                    }
                    .padding(.horizontal, 14)
                }

                if let error = viewModel.errorMessage {
                    ErrorBannerView(message: error) {
                        Task { await viewModel.loadData(context: modelContext) }
                    }
                }

                Color.clear.frame(height: 80)
            }
            .padding(.top, 8)
        }
        .background(Color.gymSurface.ignoresSafeArea())
        .task {
            await viewModel.loadData(context: modelContext)
        }
    }
}

// MARK: - Header

private struct HomeHeader: View {
    let notifications: Int

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color(hex: "#764ba2"))
                .frame(width: 36, height: 36)
                .overlay(
                    Text("R")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                )

            VStack(alignment: .leading, spacing: 1) {
                Text("Welcome Back")
                    .font(.system(size: 10))
                    .foregroundStyle(Color(hex: "#999999"))
                Text("Rodrigo 👋")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.gymDark)
            }

            Spacer()

            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(.white)
                    .frame(width: 34, height: 34)
                    .shadow(color: .black.opacity(0.08), radius: 3, y: 2)
                    .overlay(
                        Image(systemName: "bell.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.gymDark)
                    )
                if notifications > 0 {
                    Circle()
                        .fill(Color.gymRed)
                        .frame(width: 12, height: 12)
                        .overlay(Circle().stroke(.white, lineWidth: 1.5))
                        .offset(x: 3, y: -3)
                }
            }
        }
        .padding(.bottom, 12)
    }
}

// MARK: - Section Header

struct SectionHeader: View {
    let title: String
    let action: String?

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color.gymDark)
            Spacer()
            if let action {
                Text(action)
                    .font(.system(size: 11))
                    .foregroundStyle(Color(hex: "#999999"))
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 2)
    }
}

// MARK: - Workout Progress Card

private struct WorkoutProgressCard: View {
    let exercisesLeft: Int
    let progress: Double

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Workout Progress")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                Text("\(exercisesLeft) Exercises left")
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.5))
            }
            Spacer()
            ProgressRingView(progress: progress, color: .gymGreen, size: 50, strokeWidth: 5, showLabel: true)
                .overlay(
                    Text("\(Int(progress * 100))%")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, minHeight: 80)
        .background(Color.gymDark, in: RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Today's Activity

private struct TodaysActivityCard: View {
    struct Row {
        let color: Color
        let name: String
        let muscle: String
        let reps: String
    }

    private let rows: [Row] = [
        Row(color: .gymRed,   name: "Barbell Squat",   muscle: "Quads · Glutes",    reps: "6"),
        Row(color: .gymBlue,  name: "Bench Press",     muscle: "Chest · Triceps",   reps: "8"),
        Row(color: .gymGreen, name: "Pull Up",         muscle: "Back · Biceps",     reps: "8")
    ]

    var body: some View {
        HStack(spacing: 0) {
            // Red side panel
            VStack(spacing: 4) {
                Text("🏋️").font(.system(size: 20))
                Text("1,000")
                    .font(.system(size: 16, weight: .black))
                    .foregroundStyle(.white)
                Text("Calories")
                    .font(.system(size: 9))
                    .foregroundStyle(.white.opacity(0.8))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 12)
            .frame(minWidth: 64)
            .background(Color.gymRed, in: RoundedRectangle(cornerRadius: 12))
            .padding(6)

            // Exercise list
            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    ActivityRow(row: row)
                    if index < rows.count - 1 {
                        Rectangle()
                            .fill(Color(hex: "#F2F2F2"))
                            .frame(height: 1)
                    }
                }
            }
            .padding(.trailing, 12)
        }
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
    }
}

private struct ActivityRow: View {
    let row: TodaysActivityCard.Row

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(row.color)
                .frame(width: 6, height: 6)
            VStack(alignment: .leading, spacing: 2) {
                Text(row.name)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color.gymDark)
                Text(row.muscle)
                    .font(.system(size: 9))
                    .foregroundStyle(Color(hex: "#AAAAAA"))
            }
            Spacer()
            Text(row.reps)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Color.gymDark)
            Text("×3")
                .font(.system(size: 9))
                .foregroundStyle(Color(hex: "#AAAAAA"))
        }
        .padding(.vertical, 7)
        .padding(.leading, 4)
    }
}

// MARK: - Overall Status Card

private struct OverallStatusCard: View {
    let icon: String
    let iconBg: Color
    let label: String
    let value: String
    let delta: String
    let progress: Double
    let ringColor: Color

    var body: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 8)
                .fill(iconBg)
                .frame(width: 30, height: 30)
                .overlay(Text(icon).font(.system(size: 14)))

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 9))
                    .foregroundStyle(Color(hex: "#AAAAAA"))
                Text(value)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color.gymDark)
                Text(delta)
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Color.gymGreen)
            }

            Spacer(minLength: 4)

            ProgressRingView(progress: progress, color: ringColor, size: 34, strokeWidth: 4)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 11)
        .frame(maxWidth: .infinity)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [
            SavedExercise.self, WorkoutLog.self, Achievement.self,
            WorkoutRoutine.self, RoutineExercise.self, RecentSearch.self
        ], inMemory: true)
}
