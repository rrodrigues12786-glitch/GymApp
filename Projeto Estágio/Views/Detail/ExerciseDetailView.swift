// GymApp — ExerciseDetailView.swift

import SwiftUI
import SwiftData

struct ExerciseDetailView: View {
    let exerciseId: Int

    @State private var info: ExerciseInfo?
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var isFavourite = false
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                heroImage
                detailContent
                Color.clear.frame(height: 80)
            }
        }
        .background(Color.gymSurface.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    toggleFavourite()
                } label: {
                    Image(systemName: isFavourite ? "heart.fill" : "heart")
                        .foregroundStyle(isFavourite ? Color.gymRed : Color.gray)
                }
            }
        }
        .task {
            await loadExercise()
            checkFavouriteStatus()
        }
    }

    // MARK: - Hero Image

    private var heroImage: some View {
        ZStack(alignment: .bottomLeading) {
            let imageURL = info?.images.first(where: \.isMain)?.image ?? info?.images.first?.image

            CachedAsyncImage(url: imageURL.flatMap(URL.init(string:)))
                .frame(height: 250)
                .frame(maxWidth: .infinity)
                .clipped()

            LinearGradient(colors: [.clear, .black.opacity(0.6)], startPoint: .center, endPoint: .bottom)

            if let info {
                VStack(alignment: .leading, spacing: 6) {
                    Text(info.name)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)

                    Text(info.category.name)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(.white.opacity(0.25))
                        .clipShape(Capsule())
                }
                .padding(20)
            }
        }
    }

    // MARK: - Detail Content

    private var detailContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            if isLoading {
                ProgressView("Loading details...")
                    .frame(maxWidth: .infinity, minHeight: 200)
            } else if let error = errorMessage {
                ErrorBannerView(message: error) {
                    Task { await loadExercise() }
                }
            } else if let info {
                muscleSection(title: "Primary Muscles", muscles: info.muscles)
                muscleSection(title: "Secondary Muscles", muscles: info.musclesSecondary)
                equipmentSection(info.equipment)
                descriptionSection(info.exerciseDescription)
            }
        }
        .padding(20)
    }

    // MARK: - Muscles

    private func muscleSection(title: String, muscles: [Muscle]) -> some View {
        Group {
            if !muscles.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text(title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.backgroundDark)

                    FlowLayout(spacing: 8) {
                        ForEach(muscles) { muscle in
                            Text(muscle.name)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(Color.accentBlue)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.accentBlue.opacity(0.12))
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
    }

    // MARK: - Equipment

    private func equipmentSection(_ equipment: [Equipment]) -> some View {
        Group {
            if !equipment.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Equipment")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.backgroundDark)

                    FlowLayout(spacing: 8) {
                        ForEach(equipment) { item in
                            HStack(spacing: 4) {
                                Image(systemName: "dumbbell.fill")
                                    .font(.system(size: 10))
                                Text(item.name)
                                    .font(.system(size: 11, weight: .semibold))
                            }
                            .foregroundStyle(Color.accentGreen)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.accentGreen.opacity(0.12))
                            .clipShape(Capsule())
                        }
                    }
                }
            }
        }
    }

    // MARK: - Description

    private func descriptionSection(_ text: String) -> some View {
        Group {
            let cleaned = text.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            if !cleaned.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Description")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.backgroundDark)

                    Text(cleaned)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(.secondary)
                        .lineSpacing(4)
                }
            }
        }
    }

    // MARK: - Actions

    private func loadExercise() async {
        isLoading = true
        errorMessage = nil

        do {
            info = try await WgerAPIClient.shared.fetchExerciseInfo(id: exerciseId)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    private func checkFavouriteStatus() {
        let id = exerciseId
        let descriptor = FetchDescriptor<SavedExercise>(
            predicate: #Predicate { $0.baseId == id && $0.isFavourite }
        )
        isFavourite = ((try? modelContext.fetchCount(descriptor)) ?? 0) > 0
    }

    private func toggleFavourite() {
        let id = exerciseId
        let descriptor = FetchDescriptor<SavedExercise>(
            predicate: #Predicate { $0.baseId == id }
        )

        if let existing = try? modelContext.fetch(descriptor).first {
            existing.isFavourite.toggle()
            isFavourite = existing.isFavourite
            if !existing.isFavourite {
                modelContext.delete(existing)
                isFavourite = false
            }
        } else if let info {
            let saved = SavedExercise(
                baseId: exerciseId,
                name: info.name,
                categoryName: info.category.name,
                imageURL: info.images.first?.image,
                isFavourite: true
            )
            modelContext.insert(saved)
            isFavourite = true
        }
    }
}

// MARK: - Flow Layout

nonisolated struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (positions: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }

        return (positions, CGSize(width: maxWidth, height: y + rowHeight))
    }
}

#Preview {
    NavigationStack {
        ExerciseDetailView(exerciseId: 345)
    }
    .modelContainer(for: [SavedExercise.self, WorkoutLog.self, Achievement.self, WorkoutRoutine.self, RoutineExercise.self, RecentSearch.self], inMemory: true)
}
