import SwiftUI
import SwiftData

struct SearchView: View {
    @State private var viewModel = SearchViewModel()
    @FocusState private var isFocused: Bool
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        VStack(spacing: 0) {
            searchBar
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 10)

            if !viewModel.categories.isEmpty {
                categoryChips
                    .padding(.bottom, 10)
            }

            content
        }
        .background(Color.gymSurface.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadCategories()
            viewModel.loadRecentSearches(context: modelContext)
        }
        .task(id: viewModel.query) {
            do {
                try await Task.sleep(nanoseconds: 400_000_000)
            } catch {
                return
            }
            let trimmed = viewModel.query.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                await viewModel.search()
            }
        }
        .onSubmit(of: .search) {
            viewModel.saveSearch(term: viewModel.query, context: modelContext)
            viewModel.loadRecentSearches(context: modelContext)
        }
    }


    private var searchBar: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: "#AAAAAA"))

            TextField("Barbell squat...", text: $viewModel.query)
                .font(.system(size: 12))
                .foregroundStyle(Color.gymDark)
                .focused($isFocused)
                .submitLabel(.search)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            if !viewModel.query.isEmpty {
                Button {
                    viewModel.query = ""
                    viewModel.results = []
                } label: {
                    Circle()
                        .fill(Color(hex: "#E0E0E0"))
                        .frame(width: 18, height: 18)
                        .overlay(
                            Image(systemName: "xmark")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(Color(hex: "#888888"))
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isFocused ? Color.gymDark : Color.clear, lineWidth: 2)
        )
        .shadow(color: .black.opacity(0.06), radius: 3, y: 1)
    }


    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                CategoryChipView(name: "All", isSelected: viewModel.selectedCategory == nil) {
                    viewModel.selectedCategory = nil
                    Task { await viewModel.search() }
                }
                ForEach(viewModel.categories) { category in
                    CategoryChipView(
                        name: category.name,
                        isSelected: viewModel.selectedCategory == category.id
                    ) {
                        viewModel.selectedCategory = category.id
                        Task { await viewModel.search() }
                    }
                }
            }
            .padding(.horizontal, 14)
        }
    }


    @ViewBuilder
    private var content: some View {
        if viewModel.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            recentSearches
        } else if viewModel.isLoading {
            ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if let error = viewModel.errorMessage {
            ErrorBannerView(message: error) {
                Task { await viewModel.search() }
            }
            Spacer()
        } else if viewModel.results.isEmpty {
            emptyState
        } else {
            resultsList
        }
    }

    private var recentSearches: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                if !viewModel.recentSearches.isEmpty {
                    SectionHeader(title: "Recent Searches", action: nil)
                    VStack(spacing: 6) {
                        ForEach(viewModel.recentSearches) { search in
                            RecentSearchRow(term: search.term) {
                                viewModel.query = search.term
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 30))
                            .foregroundStyle(Color(hex: "#AAAAAA"))
                        Text("Search for exercises")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.gymDark)
                        Text("Find exercises by name or muscle group")
                            .font(.system(size: 11))
                            .foregroundStyle(Color(hex: "#999999"))
                    }
                    .frame(maxWidth: .infinity, minHeight: 200)
                    .padding(.top, 40)
                }
                Color.clear.frame(height: 80)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 30))
                .foregroundStyle(Color(hex: "#AAAAAA"))
            Text("No results for “\(viewModel.query)”")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.gymDark)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var resultsList: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(viewModel.results) { exercise in
                    let categoryName = viewModel.categories.first(where: { $0.id == exercise.category })?.name ?? "Exercise"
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
                        }
                    }
                    .buttonStyle(.plain)
                }
                Color.clear.frame(height: 80)
            }
            .padding(.horizontal, 14)
            .padding(.top, 4)
        }
    }

    private func accentColor(for categoryId: Int) -> Color {
        [Color.gymRed, .gymBlue, .gymGreen, .gymGold][categoryId % 4]
    }

    private func pastelColor(for categoryId: Int) -> Color {
        [Color.gymPastelRed, .gymPastelBlue, .gymPastelGreen, .gymPastelOrange][categoryId % 4]
    }
}


private struct RecentSearchRow: View {
    let term: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(hex: "#EFEFEF"))
                    .frame(width: 30, height: 30)
                    .overlay(
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 12))
                            .foregroundStyle(Color(hex: "#888888"))
                    )
                Text(term)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.gymDark)
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 11))
                    .foregroundStyle(Color(hex: "#CCCCCC"))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.04), radius: 2, y: 1)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        SearchView()
    }
    .modelContainer(for: [
        RecentSearch.self, SavedExercise.self, WorkoutLog.self,
        Achievement.self, WorkoutRoutine.self, RoutineExercise.self
    ], inMemory: true)
}
