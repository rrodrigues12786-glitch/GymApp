import SwiftUI
import SwiftData

struct ExploreView: View {
    @State private var viewModel = ExploreViewModel()
    @State private var showSearch = false

    private var collectionCategories: [ExerciseCategory] {
        Array(viewModel.categories.sorted { $0.name < $1.name }.prefix(3))
    }

    private var heroCardioCategory: ExerciseCategory? {
        viewModel.categories.first { $0.name.lowercased().contains("cardio") }
            ?? viewModel.categories.first { $0.id == 2 }
    }

    private var heroChestCategory: ExerciseCategory? {
        viewModel.categories.first { $0.name.lowercased().contains("chest") }
            ?? viewModel.categories.first { $0.id == 11 }
    }

    private let collectionBackgrounds: [Color] = [.gymPastelOrange, .gymPastelPurple, .gymPastelGreen]

    var body: some View {
        NavigationStack {
            ScrollViewReader { scrollProxy in
                ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Discover")
                        .font(.system(size: 24, weight: .black))
                        .foregroundStyle(Color.gymDark)
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    SectionHeader(title: "Popular Exercises", action: "See more →")
                    HStack(spacing: 8) {
                        Button {
                            if let cat = heroCardioCategory {
                                Task {
                                    await viewModel.filterByCategory(cat.id)
                                    withAnimation { scrollProxy.scrollTo("browseAll", anchor: .top) }
                                }
                            }
                        } label: {
                            HeroCard(
                                symbol: "flame.fill",
                                title: "HIIT Cardio",
                                subtitle: "15 workouts",
                                rating: "4.9",
                                bg: .gymRed
                            )
                        }
                        .buttonStyle(.plain)

                        Button {
                            if let cat = heroChestCategory {
                                Task {
                                    await viewModel.filterByCategory(cat.id)
                                    withAnimation { scrollProxy.scrollTo("browseAll", anchor: .top) }
                                }
                            }
                        } label: {
                            HeroCard(
                                symbol: "dumbbell.fill",
                                title: "Strength Plan",
                                subtitle: "24 workouts",
                                rating: "4.8",
                                bg: .gymDark
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 14)

                    if !collectionCategories.isEmpty {
                        SectionHeader(title: "Our Collection", action: "See more →")
                        VStack(spacing: 8) {
                            ForEach(Array(collectionCategories.enumerated()), id: \.element.id) { index, category in
                                let count = viewModel.exercises.filter { $0.category == category.id }.count
                                Button {
                                    Task {
                                        await viewModel.filterByCategory(category.id)
                                        withAnimation { scrollProxy.scrollTo("browseAll", anchor: .top) }
                                    }
                                } label: {
                                    CollectionCard(
                                        symbol: categoryIcon(for: category.name),
                                        title: category.name,
                                        subtitle: count > 0 ? "💪 \(count) Exercises" : "💪 Exercises",
                                        bg: collectionBackgrounds[index % collectionBackgrounds.count]
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 14)
                    }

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
                            .id("browseAll")
                        LazyVStack(spacing: 8) {
                            ForEach(viewModel.exercises) { exercise in
                                let categoryName = viewModel.categories.first(where: { $0.id == exercise.category })?.name ?? "Unknown"
                                NavigationLink(destination: ExerciseDetailView(exerciseId: exercise.id)) {
                                    ExerciseRowCard(
                                        name: viewModel.exerciseNames[exercise.id] ?? "Exercise #\(exercise.id)",
                                        meta: categoryName,
                                        tag: "\(exercise.muscles.count) muscles",
                                        accent: accentColor(for: exercise.category),
                                        pastel: pastelColor(for: exercise.category),
                                        symbol: categoryIcon(for: categoryName),
                                        imageURL: viewModel.exerciseImages[exercise.id],
                                        muscleImageURL: viewModel.muscleImages[exercise.id]
                                    )
                                    .onAppear {
                                        viewModel.resolveName(for: exercise.id)
                                        viewModel.resolveImages(for: exercise.id)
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
    }

    private func accentColor(for categoryId: Int) -> Color {
        [Color.gymRed, .gymBlue, .gymGreen, .gymGold][categoryId % 4]
    }

    private func pastelColor(for categoryId: Int) -> Color {
        [Color.gymPastelRed, .gymPastelBlue, .gymPastelGreen, .gymPastelOrange][categoryId % 4]
    }
}

func categoryIcon(for name: String) -> String {
    switch name.lowercased() {
    case let n where n.contains("chest"): return "figure.strengthtraining.traditional"
    case let n where n.contains("cardio"): return "figure.run"
    case let n where n.contains("ab"): return "figure.core.training"
    case let n where n.contains("arm"): return "dumbbell.fill"
    case let n where n.contains("leg"): return "figure.walk"
    case let n where n.contains("back"): return "figure.cooldown"
    case let n where n.contains("calve"): return "figure.step.training"
    case let n where n.contains("shoulder"): return "figure.boxing"
    default: return "dumbbell.fill"
    }
}

// MARK: - Hero Card

private struct HeroCard: View {
    let symbol: String
    let title: String
    let subtitle: String
    let rating: String
    let bg: Color

    var body: some View {
        ZStack {
            HStack {
                Spacer()
                Image(systemName: symbol)
                    .font(.system(size: 52, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.22))
                    .padding(.trailing, 6)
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


private struct CollectionCard: View {
    let symbol: String
    let title: String
    let subtitle: String
    let bg: Color

    var body: some View {
        ZStack {
            HStack {
                Spacer()
                Image(systemName: symbol)
                    .font(.system(size: 42, weight: .semibold))
                    .foregroundStyle(Color.gymDark.opacity(0.22))
                    .padding(.trailing, 14)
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


struct ExerciseRowCard: View {
    let name: String
    let meta: String
    let tag: String
    let accent: Color
    let pastel: Color
    let symbol: String
    var imageURL: URL? = nil
    var muscleImageURL: URL? = nil

    var body: some View {
        HStack(spacing: 11) {
            thumbnail
                .frame(width: 46, height: 46)
                .clipShape(RoundedRectangle(cornerRadius: 12))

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

    @ViewBuilder
    private var thumbnail: some View {
        if let imageURL {
            RemoteImageView(url: imageURL, fit: .cover)
                .background(pastel)
        } else if let muscleImageURL {
            ZStack {
                pastel
                RemoteImageView(url: muscleImageURL, fit: .contain)
                    .padding(4)
            }
        } else {
            ZStack {
                pastel
                Image(systemName: symbol)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(accent)
            }
        }
    }
}

#Preview {
    ExploreView()
        .modelContainer(for: [
            SavedExercise.self, WorkoutLog.self, Achievement.self,
            WorkoutRoutine.self, RoutineExercise.self, RecentSearch.self
        ], inMemory: true)
}
