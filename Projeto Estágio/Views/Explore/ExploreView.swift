// GymApp — ExploreView.swift

import SwiftUI
import SwiftData

struct ExploreView: View {
    @State private var viewModel = ExploreViewModel()
    @State private var showSearch = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Discover")
                        .font(.system(size: 24, weight: .black))
                        .foregroundStyle(Color.gymDark)
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    SectionHeader(title: "Popular Exercises", action: "See more →")
                    HStack(spacing: 8) {
                        HeroCard(
                            emoji: "🔥",
                            title: "HIIT Cardio",
                            subtitle: "15 workouts",
                            rating: "4.9",
                            bg: .gymRed
                        )
                        HeroCard(
                            emoji: "💪",
                            title: "Strength Plan",
                            subtitle: "24 workouts",
                            rating: "4.8",
                            bg: .gymDark
                        )
                    }
                    .padding(.horizontal, 14)

                    SectionHeader(title: "Our Collection", action: "See more →")
                    VStack(spacing: 8) {
                        CollectionCard(
                            emoji: "🏋️",
                            title: "Chest & abdominal exercises",
                            subtitle: "💪 12 Exercise",
                            bg: .gymPastelOrange
                        )
                        CollectionCard(
                            emoji: "🤸",
                            title: "Back & shoulder exercises",
                            subtitle: "💪 12 Exercise",
                            bg: .gymPastelPurple
                        )
                        CollectionCard(
                            emoji: "🦵",
                            title: "Leg & glute exercises",
                            subtitle: "💪 10 Exercise",
                            bg: .gymPastelGreen
                        )
                    }
                    .padding(.horizontal, 14)

                    if !viewModel.categories.isEmpty {
                        SectionHeader(title: "Categories", action: nil)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                CategoryChipView(name: "All", isSelected: viewModel.selectedCategory == nil) {
                                    Task { await viewModel.filterByCategory(nil) }
                                }
                                ForEach(viewModel.categories) { category in
                                    CategoryChipView(
                                        name: category.name,
                                        isSelected: viewModel.selectedCategory == category.id
                                    ) {
                                        Task { await viewModel.filterByCategory(category.id) }
                                    }
                                }
                            }
                            .padding(.horizontal, 14)
                        }
                    }

                    if !viewModel.exercises.isEmpty {
                        SectionHeader(title: "Browse all", action: nil)
                        LazyVStack(spacing: 8) {
                            ForEach(viewModel.exercises) { exercise in
                                NavigationLink(destination: ExerciseDetailView(exerciseId: exercise.id)) {
                                    ExerciseRowCard(
                                        name: "Exercise #\(exercise.id)",
                                        meta: viewModel.categories.first(where: { $0.id == exercise.category })?.name ?? "Unknown",
                                        tag: "\(exercise.muscles.count) muscles",
                                        accent: accentColor(for: exercise.category),
                                        pastel: pastelColor(for: exercise.category),
                                        emoji: "💪"
                                    )
                                    .onAppear {
                                        if exercise.id == viewModel.exercises.last?.id {
                                            Task { await viewModel.loadNextPage() }
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                            }

                            if viewModel.isLoadingMore {
                                ProgressView().padding(.vertical, 12)
                            }
                        }
                        .padding(.horizontal, 14)
                    }

                    if viewModel.isLoading && viewModel.exercises.isEmpty {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                    }

                    if let error = viewModel.errorMessage {
                        ErrorBannerView(message: error) {
                            Task { await viewModel.loadInitial() }
                        }
                    }

                    Color.clear.frame(height: 80)
                }
            }
            .background(Color.white.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSearch = true
                    } label: {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(Color.gymDark)
                    }
                }
            }
            .navigationDestination(isPresented: $showSearch) {
                SearchView()
            }
            .task {
                if viewModel.exercises.isEmpty {
                    await viewModel.loadInitial()
                }
            }
        }
    }

    private func accentColor(for categoryId: Int) -> Color {
        [Color.gymRed, .gymBlue, .gymGreen, .gymGold][categoryId % 4]
    }

    private func pastelColor(for categoryId: Int) -> Color {
        [Color.gymPastelRed, .gymPastelBlue, .gymPastelGreen, .gymPastelOrange][categoryId % 4]
    }
}

// MARK: - Hero Card

private struct HeroCard: View {
    let emoji: String
    let title: String
    let subtitle: String
    let rating: String
    let bg: Color

    var body: some View {
        ZStack {
            // Ghost emoji at trailing edge
            HStack {
                Spacer()
                Text(emoji)
                    .font(.system(size: 52))
                    .opacity(0.18)
                    .padding(.trailing, -4)
            }

            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("⭐ \(rating)")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Color.white.opacity(0.18), in: Capsule())
                    Spacer()
                }
                Spacer()
                Text(title)
                    .font(.system(size: 14, weight: .heavy))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.top, 2)
            }
            .padding(14)
        }
        .frame(maxWidth: .infinity, minHeight: 134)
        .background(bg, in: RoundedRectangle(cornerRadius: 16))
        .clipped()
    }
}

// MARK: - Collection Card

private struct CollectionCard: View {
    let emoji: String
    let title: String
    let subtitle: String
    let bg: Color

    var body: some View {
        ZStack {
            HStack {
                Spacer()
                Text(emoji)
                    .font(.system(size: 46))
                    .opacity(0.22)
                    .padding(.trailing, 8)
            }

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundStyle(Color.gymDark)
                        .lineLimit(2)
                        .frame(maxWidth: 190, alignment: .leading)
                    Text(subtitle)
                        .font(.system(size: 10))
                        .foregroundStyle(Color(hex: "#888888"))
                }
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 16)
        }
        .frame(maxWidth: .infinity, minHeight: 78)
        .background(bg, in: RoundedRectangle(cornerRadius: 16))
        .clipped()
    }
}

// MARK: - Exercise Row Card (shared)

struct ExerciseRowCard: View {
    let name: String
    let meta: String
    let tag: String
    let accent: Color
    let pastel: Color
    let emoji: String

    var body: some View {
        HStack(spacing: 11) {
            RoundedRectangle(cornerRadius: 12)
                .fill(pastel)
                .frame(width: 46, height: 46)
                .overlay(Text(emoji).font(.system(size: 22)))

            VStack(alignment: .leading, spacing: 3) {
                Text(name)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.gymDark)
                Text(meta)
                    .font(.system(size: 10))
                    .foregroundStyle(Color(hex: "#AAAAAA"))
            }

            Spacer()

            Text(tag)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(accent)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(pastel, in: Capsule())
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 11)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
    }
}

#Preview {
    ExploreView()
        .modelContainer(for: [
            SavedExercise.self, WorkoutLog.self, Achievement.self,
            WorkoutRoutine.self, RoutineExercise.self, RecentSearch.self
        ], inMemory: true)
}
