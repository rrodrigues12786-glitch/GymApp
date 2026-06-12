import SwiftUI
import SwiftData
import PhotosUI

struct ProfileView: View {
    @State private var viewModel = ProfileViewModel()
    @State private var showCreateRoutine = false
    @State private var showBuildRoutine = false
    @State private var showEditProfile = false
    @Environment(\.modelContext) private var modelContext

    private var displayName: String {
        let name = viewModel.profile?.name.trimmingCharacters(in: .whitespaces) ?? ""
        return name.isEmpty ? "Set up your profile" : name
    }

    private var displayTagline: String {
        let tagline = viewModel.profile?.tagline.trimmingCharacters(in: .whitespaces) ?? ""
        return tagline.isEmpty ? "Fitness enthusiast" : tagline
    }

    @ViewBuilder
    private var avatar: some View {
        if let data = viewModel.profile?.avatarImageData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: 58, height: 58)
                .clipShape(Circle())
        } else {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.gymRed, Color(hex: "#764ba2")],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
                .frame(width: 58, height: 58)
                .overlay(
                    Text(viewModel.profile?.initial ?? "?")
                        .font(.system(size: 22, weight: .black))
                        .foregroundStyle(.white)
                )
        }
    }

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
        .sheet(isPresented: $showCreateRoutine, onDismiss: {
            viewModel.loadData(context: modelContext)
        }) {
            CreateRoutineSheet {
                viewModel.loadData(context: modelContext)
            }
        }
        .sheet(isPresented: $showBuildRoutine, onDismiss: {
            viewModel.loadRoutines(context: modelContext)
        }) {
            BuildRoutineView {
                viewModel.loadRoutines(context: modelContext)
            }
        }
        .sheet(isPresented: $showEditProfile) {
            EditProfileSheet(
                name: viewModel.profile?.name ?? "",
                tagline: viewModel.profile?.tagline ?? "",
                avatarImageData: viewModel.profile?.avatarImageData
            ) { name, tagline, imageData in
                viewModel.saveProfile(
                    name: name, tagline: tagline,
                    avatarImageData: imageData, context: modelContext
                )
            }
        }
    }


    private var heroCard: some View {
        VStack(spacing: 10) {
            avatar
                .overlay(
                    Circle().stroke(Color.white.opacity(0.25), lineWidth: 3)
                )

            Text(displayName)
                .font(.system(size: 16, weight: .heavy))
                .foregroundStyle(.white)

            Text(displayTagline)
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.45))

            Button {
                showEditProfile = true
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "pencil")
                        .font(.system(size: 9, weight: .semibold))
                    Text("Edit Profile")
                        .font(.system(size: 10, weight: .semibold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Color.white.opacity(0.12), in: Capsule())
            }
            .accessibilityLabel("Edit profile")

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

    
    private var myRoutinesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("My Routines")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.gymDark)
                Spacer()
                Button {
                    showBuildRoutine = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 12))
                        Text("New")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundStyle(Color.gymRed)
                }
                .accessibilityLabel("Build new routine")
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 2)

            if viewModel.routineProgress.isEmpty {
                routinesEmptyState
                    .padding(.horizontal, 14)
            } else {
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
    }

    private var routinesEmptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "dumbbell")
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(Color.gymRed)
            Text("No routines yet")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color.gymDark)
            Text("Build your first routine to track sets, reps and progress.")
                .font(.system(size: 11))
                .foregroundStyle(Color(hex: "#999999"))
                .multilineTextAlignment(.center)
            Button {
                showBuildRoutine = true
            } label: {
                Text("Build a Routine")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 9)
                    .background(Color.gymRed, in: Capsule())
            }
            .accessibilityLabel("Build your first routine")
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .padding(.horizontal, 16)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
    }

    private func routineStyle(at index: Int) -> (String, Color) {
        let emojis = ["🔥", "💪", "🦵", "🏃"]
        let pastels: [Color] = [.gymPastelRed, .gymPastelBlue, .gymPastelGreen, .gymPastelOrange]
        return (emojis[index % emojis.count], pastels[index % pastels.count])
    }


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


private struct FavouriteCard: View {
    let saved: SavedExercise

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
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

private struct EditProfileSheet: View {
    @State private var name: String
    @State private var tagline: String
    @State private var avatarImageData: Data?
    @State private var photoItem: PhotosPickerItem?
    @Environment(\.dismiss) private var dismiss

    let onSave: (String, String, Data?) -> Void

    init(name: String, tagline: String, avatarImageData: Data?, onSave: @escaping (String, String, Data?) -> Void) {
        _name = State(initialValue: name)
        _tagline = State(initialValue: tagline)
        _avatarImageData = State(initialValue: avatarImageData)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        VStack(spacing: 10) {
                            avatarPreview
                            PhotosPicker(selection: $photoItem, matching: .images) {
                                Text(avatarImageData == nil ? "Add Photo" : "Change Photo")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(Color.gymRed)
                            }
                            if avatarImageData != nil {
                                Button("Remove Photo", role: .destructive) {
                                    avatarImageData = nil
                                    photoItem = nil
                                }
                                .font(.system(size: 12))
                            }
                        }
                        Spacer()
                    }
                    .padding(.vertical, 8)
                }

                Section("Name") {
                    TextField("Your name", text: $name)
                }
                Section("Tagline") {
                    TextField("Fitness enthusiast", text: $tagline)
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(name, tagline, avatarImageData)
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
            .onChange(of: photoItem) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self) {
                        avatarImageData = data
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var avatarPreview: some View {
        if let data = avatarImageData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: 80, height: 80)
                .clipShape(Circle())
        } else {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.gymRed, Color(hex: "#764ba2")],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
                .frame(width: 80, height: 80)
                .overlay(
                    Text(name.trimmingCharacters(in: .whitespaces).isEmpty ? "?" : String(name.trimmingCharacters(in: .whitespaces).prefix(1)).uppercased())
                        .font(.system(size: 30, weight: .black))
                        .foregroundStyle(.white)
                )
        }
    }
}

#Preview {
    ProfileView()
        .modelContainer(for: [
            WorkoutLog.self, SavedExercise.self, Achievement.self,
            WorkoutRoutine.self, RoutineExercise.self, RecentSearch.self,
            UserProfile.self
        ], inMemory: true)
}
