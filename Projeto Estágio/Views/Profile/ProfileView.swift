// GymApp — ProfileView.swift

import SwiftUI
import SwiftData

struct ProfileView: View {
    @State private var viewModel = ProfileViewModel()
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                heroCard
                    .padding(.horizontal, 14)
                    .padding(.top, 12)

                thisWeekRow
                    .padding(.horizontal, 14)

                myRoutinesSection

                achievementsSection

                favouritesSection

                Color.clear.frame(height: 80)
            }
        }
        .background(Color.gymSurface.ignoresSafeArea())
        .task {
            viewModel.loadData(context: modelContext)
        }
    }

    // MARK: - Hero Card

    private var heroCard: some View {
        VStack(spacing: 10) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.gymRed, Color(hex: "#764ba2")],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
                .frame(width: 58, height: 58)
                .overlay(
                    Text("R")
                        .font(.system(size: 22, weight: .black))
                        .foregroundStyle(.white)
                )
                .overlay(
                    Circle().stroke(Color.white.opacity(0.25), lineWidth: 3)
                )

            Text("Rodrigo Rodrigues")
                .font(.system(size: 16, weight: .heavy))
                .foregroundStyle(.white)

            Text("Fitness enthusiast")
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.45))

            HStack(spacing: 0) {
                heroStat(value: "\(viewModel.totalWorkouts)", label: "Workouts")
                heroDivider
                heroStat(value: "\(viewModel.totalExercises)", label: "Exercises")
                heroDivider
                heroStat(value: "🔥 \(viewModel.currentStreak)", label: "Streak")
            }
            .padding(.top, 6)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(Color.gymDark, in: RoundedRectangle(cornerRadius: 18))
    }

    private func heroStat(value: String, label: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 18, weight: .heavy))
                .foregroundStyle(.white)
            Text(label)
                .font(.system(size: 9))
                .foregroundStyle(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
    }

    private var heroDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.1))
            .frame(width: 1, height: 30)
    }

    // MARK: - This Week Row

    private var thisWeekRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("This Week")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.gymDark)
                Spacer()
            }
            HStack(spacing: 8) {
                StatCardView(icon: "🏋️", value: "\(viewModel.weekSessions)", label: "Sessions")
                StatCardView(icon: "⏱", value: "\(viewModel.weekMinutes)", label: "Active Min")
                StatCardView(
                    icon: "⚡",
                    value: viewModel.weekKcal > 999
                        ? String(format: "%.1fk", Double(viewModel.weekKcal) / 1000)
                        : "\(viewModel.weekKcal)",
                    label: "Kcal"
                )
            }
        }
    }

    // MARK: - My Routines

    private var myRoutinesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "My Routines", action: "See more →")
            VStack(spacing: 8) {
                ForEach(Array(viewModel.routineProgress.enumerated()), id: \.element.id) { index, routine in
                    let (emoji, pastel) = routineStyle(at: index)
                    RoutineCardView(
                        name: routine.name,
                        meta: "\(routine.exerciseCount) exercises",
                        progress: routine.progress,
                        color: routine.color,
                        emoji: emoji,
                        pastel: pastel
                    )
                }
            }
            .padding(.horizontal, 14)
        }
    }

    private func routineStyle(at index: Int) -> (String, Color) {
        let emojis = ["🔥", "💪", "🦵", "🏃"]
        let pastels: [Color] = [.gymPastelRed, .gymPastelBlue, .gymPastelGreen, .gymPastelOrange]
        return (emojis[index % emojis.count], pastels[index % pastels.count])
    }

    // MARK: - Achievements

    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Achievements", action: "See more →")

            if let latest = viewModel.achievements.first(where: { $0.unlockedAt != nil }) {
                AchievementBanner(achievement: latest)
                    .padding(.horizontal, 14)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(viewModel.achievements) { achievement in
                        AchievementBadgeView(achievement: achievement)
                    }
                }
                .padding(.horizontal, 14)
            }
        }
    }

    // MARK: - Favourites

    @ViewBuilder
    private var favouritesSection: some View {
        if !viewModel.favourites.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                SectionHeader(title: "Favourites", action: nil)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(viewModel.favourites) { favourite in
                            FavouriteCard(saved: favourite)
                        }
                    }
                    .padding(.horizontal, 14)
                }
            }
        }
    }
}

// MARK: - Achievement Banner

private struct AchievementBanner: View {
    let achievement: Achievement

    var body: some View {
        ZStack {
            HStack {
                Spacer()
                Text("🏆")
                    .font(.system(size: 58))
                    .opacity(0.08)
                    .padding(.trailing, 8)
            }

            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gymGold)
                    .frame(width: 40, height: 40)
                    .overlay(Text(achievement.icon).font(.system(size: 20)))

                VStack(alignment: .leading, spacing: 2) {
                    Text(achievement.title)
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundStyle(.white)
                    Text(achievement.descriptionText)
                        .font(.system(size: 10))
                        .foregroundStyle(.white.opacity(0.5))
                }

                Spacer()

                Text("NEW")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.gymGold, in: Capsule())
            }
            .padding(EdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14))
        }
        .background(
            LinearGradient(
                colors: [Color.gymDark, Color(hex: "#2E4070")],
                startPoint: .leading, endPoint: .trailing
            ),
            in: RoundedRectangle(cornerRadius: 14)
        )
        .clipped()
    }
}

// MARK: - Favourite Card

private struct FavouriteCard: View {
    let saved: SavedExercise

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gymPastelRed)
                .frame(width: 120, height: 70)
                .overlay(Text("💪").font(.system(size: 28)))
            Text(saved.name)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color.gymDark)
                .lineLimit(1)
            Text(saved.categoryName)
                .font(.system(size: 9))
                .foregroundStyle(Color(hex: "#AAAAAA"))
        }
        .frame(width: 120)
        .padding(8)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
    }
}

#Preview {
    ProfileView()
        .modelContainer(for: [
            WorkoutLog.self, SavedExercise.self, Achievement.self,
            WorkoutRoutine.self, RoutineExercise.self, RecentSearch.self
        ], inMemory: true)
}
