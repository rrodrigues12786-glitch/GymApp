import SwiftUI
import SwiftData

struct ExerciseDetailView: View {
    let exerciseId: Int

    @State private var info: ExerciseInfo?
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var isFavourite = false
    @State private var videos: [ExerciseVideo] = []
    @State private var isLoadingVideos = false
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


    private var heroImage: some View {
        ZStack(alignment: .bottomLeading) {
            galleryView
                .frame(height: 280)
                .frame(maxWidth: .infinity)
                .clipped()

            LinearGradient(colors: [.clear, .black.opacity(0.6)], startPoint: .center, endPoint: .bottom)
                .frame(height: 280)
                .allowsHitTesting(false)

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

    @ViewBuilder
    private var galleryView: some View {
        if let images = info?.images, !images.isEmpty {
            TabView {
                ForEach(images) { image in
                    RemoteImageView(url: URL(string: image.image), fit: .cover)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
        } else {
            ZStack {
                Color.gymSurface
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.system(size: 64))
                    .foregroundStyle(Color.gymDark.opacity(0.3))
            }
        }
    }

    @ViewBuilder
    private func muscleDiagramSection(_ muscles: [Muscle]) -> some View {
        if !muscles.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("Muscles Worked")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.backgroundDark)

                HStack(spacing: 12) {
                    Spacer(minLength: 0)
                    ForEach(muscles.prefix(3)) { muscle in
                        RemoteImageView(url: muscleDiagramURL(muscle), fit: .contain)
                            .frame(width: 80, height: 120)
                    }
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(Color.gymPastelRed, in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func muscleDiagramURL(_ muscle: Muscle) -> URL? {
        if let path = muscle.imageUrlMain, !path.isEmpty {
            if path.hasPrefix("http") { return URL(string: path) }
            let trimmed = path.hasPrefix("/") ? path : "/" + path
            return URL(string: "https://wger.de" + trimmed)
        }
        return URL(string: "https://wger.de/static/images/muscles/main/muscle-\(muscle.id).svg")
    }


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
                if isLoadingVideos {
                    ProgressView("Loading videos…")
                        .frame(maxWidth: .infinity, minHeight: 60)
                } else if !videos.isEmpty {
                    videoSection
                }
                if !info.muscles.isEmpty || !info.musclesSecondary.isEmpty {
                    muscleDiagramSection(info.muscles)
                    muscleSection(title: "Primary Muscles", muscles: info.muscles)
                    muscleSection(title: "Secondary Muscles", muscles: info.musclesSecondary)
                }
                if !info.equipment.isEmpty {
                    equipmentSection(info.equipment)
                }
                descriptionSection(info.exerciseDescription)
            }
        }
        .padding(20)
    }


    private func muscleSection(title: String, muscles: [Muscle]) -> some View {
        Group {
            if !muscles.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text(title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.backgroundDark)

                    FlowLayout(spacing: 8) {
                        ForEach(muscles) { muscle in
                            Text(muscle.displayName)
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


    private var videoSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Demo Videos")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color.gymDark)

            ForEach(videos.filter { $0.playableURL != nil || $0.embedURLString != nil }) { video in
                ExerciseVideoCard(video: video)
            }
        }
    }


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


    private func loadExercise() async {
        isLoading = true
        errorMessage = nil

        do {
            let loaded = try await WgerAPIClient.shared.fetchExerciseInfo(id: exerciseId)
            info = loaded
            await loadVideos(from: loaded)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    private func loadVideos(from info: ExerciseInfo) async {
        if !info.videos.isEmpty {
            videos = info.videos
            return
        }
        isLoadingVideos = true
        let fetched = (try? await WgerAPIClient.shared.fetchVideos(exerciseBaseId: exerciseId)) ?? []
        videos = fetched
        isLoadingVideos = false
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
        ExerciseDetailView(exerciseId: 203)
    }
    .modelContainer(for: [SavedExercise.self, WorkoutLog.self, Achievement.self, WorkoutRoutine.self, RoutineExercise.self, RecentSearch.self], inMemory: true)
}
