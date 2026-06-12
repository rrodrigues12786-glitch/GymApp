import SwiftUI
import SwiftData

struct HomeView: View {
    @State private var viewModel = HomeViewModel()
    @State private var showLogWorkout = false
    @State private var showBuildRoutine = false
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            scrollContent
        }
    }

    private var scrollContent: some View {
        ScrollView {
            VStack(spacing: 12) {
                HomeHeader(notifications: 3)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 0)

                WorkoutProgressCard(
                    sessionsLeft: max(5 - viewModel.weekSessions, 0),
                    progress: min(max(Double(viewModel.weekSessions) / 5.0, 0.0), 1.0)
                )
                .padding(.horizontal, 14)

                VStack(spacing: 10) {
                    HStack {
                        Text("Today's Activity")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color.gymDark)
                        Spacer()
                        Button {
                            showLogWorkout = true
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 12))
                                Text("Log")
                                    .font(.system(size: 11, weight: .semibold))
                            }
                            .foregroundStyle(Color.gymRed)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 2)

                    TodaysActivityCard(
                        todaysLog: viewModel.todaysLog,
                        weeklyCalories: viewModel.totalKcal
                    )
                    .padding(.horizontal, 14)

                    if viewModel.todaysLog == nil {
                        HStack {
                            Spacer()
                            Button {
                                showLogWorkout = true
                            } label: {
                                Text("Log your workout →")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundStyle(Color.gymRed)
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 14)
                    }
                }

                myRoutinesSection

                VStack(spacing: 10) {
                    SectionHeader(title: "Overall Status", action: "See more →")
                    HStack(spacing: 8) {
                        OverallStatusCard(
                            icon: "🔥", iconBg: .gymPastelRed,
                            label: "Streak", value: "\(viewModel.currentStreak) d",
                            delta: "\(viewModel.currentStreak) day streak",
                            progress: min(max(Double(viewModel.currentStreak) / 7.0, 0.0), 1.0),
                            ringColor: .gymRed
                        )
                        OverallStatusCard(
                            icon: "⚡", iconBg: .gymPastelYellow,
                            label: "Kcal", value: "\(viewModel.totalKcal)",
                            delta: "\(viewModel.totalKcal) kcal",
                            progress: min(max(Double(min(viewModel.totalKcal, 2000)) / 2000.0, 0.0), 1.0),
                            ringColor: .gymGold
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
        .sheet(isPresented: $showLogWorkout, onDismiss: {
            Task { await viewModel.loadData(context: modelContext) }
        }) {
            LogWorkoutSheet()
        }
        .sheet(isPresented: $showBuildRoutine, onDismiss: {
            viewModel.loadRoutines(context: modelContext)
        }) {
            BuildRoutineView {
                viewModel.loadRoutines(context: modelContext)
            }
        }
    }

    private var myRoutinesSection: some View {
        VStack(spacing: 10) {
            HStack {
                Text("My Routines")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.gymDark)
                Spacer()
                Button {
                    showBuildRoutine = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                            .font(.system(size: 11, weight: .bold))
                        Text("New")
                            .font(.system(size: 11))
                    }
                    .foregroundStyle(Color(hex: "#999999"))
                }
                .accessibilityLabel("New routine")
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 2)

            if viewModel.routines.isEmpty {
                MyRoutinesEmptyCard()
                    .padding(.horizontal, 14)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(viewModel.routines) { routine in
                            NavigationLink {
                                RoutineDetailView(routine: routine)
                            } label: {
                                MyRoutineCard(routine: routine)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.bottom, 14)
            }
        }
    }
}


private struct MyRoutinesEmptyCard: View {
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "figure.strengthtraining.traditional")
                .font(.system(size: 28))
                .foregroundStyle(Color(hex: "#AAAAAA"))
            Text("No routines yet")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color.gymDark)
            Text("Tap + New to build your first workout")
                .font(.system(size: 10))
                .foregroundStyle(Color(hex: "#AAAAAA"))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 2, y: 1)
    }
}


private struct MyRoutineCard: View {
    let routine: WorkoutRoutine
    private let cardWidth: CGFloat = 220

    private var completedCount: Int {
        routine.exercises.filter(\.isCompleted).count
    }

    private var progress: Double {
        routine.exercises.isEmpty ? 0.0 : Double(completedCount) / Double(routine.exercises.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(hex: routine.colorHex))
                .frame(width: 38, height: 38)
                .overlay(
                    Image(systemName: "figure.strengthtraining.traditional")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                )

            Text(routine.name)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color.gymDark)
                .lineLimit(1)

            Text("\(routine.exercises.count) exercises")
                .font(.system(size: 10))
                .foregroundStyle(Color(hex: "#AAAAAA"))

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(hex: "#F0F0F0"))
                        .frame(height: 4)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(hex: routine.colorHex))
                        .frame(
                            width: progress > 0 ? max(geo.size.width * progress, 8) : 0,
                            height: 4
                        )
                }
            }
            .frame(height: 4)

            Text("\(Int(progress * 100))% done")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(Color(hex: "#555555"))
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(Color(hex: "#F5F6F8"), in: Capsule())
        }
        .padding(EdgeInsets(top: 14, leading: 14, bottom: 14, trailing: 14))
        .frame(width: cardWidth, alignment: .leading)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.07), radius: 4, y: 2)
    }
}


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


private struct WorkoutProgressCard: View {
    let sessionsLeft: Int
    let progress: Double

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Workout Progress")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                Text("\(sessionsLeft) sessions left this week")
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


private struct TodaysActivityCard: View {
    struct Row {
        let color: Color
        let name: String
        let muscle: String
        let reps: String
    }

    let todaysLog: WorkoutLog?
    let weeklyCalories: Int

    private static let placeholderRows: [Row] = [
        Row(color: .gymRed,   name: "Barbell Squat",   muscle: "Quads · Glutes",    reps: "6"),
        Row(color: .gymBlue,  name: "Bench Press",     muscle: "Chest · Triceps",   reps: "8"),
        Row(color: .gymGreen, name: "Pull Up",         muscle: "Back · Biceps",     reps: "8")
    ]

    private var caloriesText: String {
        if let log = todaysLog {
            return "\(log.kcalBurned)"
        }
        return "\(weeklyCalories)"
    }

    private var rows: [Row] {
        if let log = todaysLog {
            return [
                Row(color: .gymRed, name: log.routineName.isEmpty ? "Workout" : log.routineName,
                    muscle: "Today's session", reps: "\(log.durationMinutes)m"),
                Row(color: .gymBlue, name: "Rest day", muscle: "Recovery", reps: "—"),
                Row(color: .gymGreen, name: "Rest day", muscle: "Recovery", reps: "—")
            ]
        }
        return Self.placeholderRows
    }

    private var rowsDimmed: Bool { todaysLog == nil }

    var body: some View {
        HStack(spacing: 0) {
            VStack(spacing: 4) {
                Text("🏋️").font(.system(size: 20))
                Text(caloriesText)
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
            .opacity(rowsDimmed ? 0.45 : 1.0)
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
