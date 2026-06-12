import SwiftUI
import SwiftData

struct StatsView: View {
    @State private var viewModel = StatsViewModel()
    @State private var showWeightPicker = false
    @State private var draftWeight: Double = 70.0
    @Environment(\.modelContext) private var modelContext

    private var weekdayLabels: [String] {
        let calendar = Calendar.current
        let startOfWeek = DateHelpers.startOfWeek()
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return (0..<7).map { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: startOfWeek) ?? startOfWeek
            return formatter.string(from: date)
        }
    }

    private var activeIndex: Int {
        let calendar = Calendar.current
        let startOfWeek = DateHelpers.startOfWeek()
        let diff = calendar.dateComponents([.day], from: startOfWeek, to: Date()).day ?? 0
        return max(0, min(diff, 6))
    }

    private func heightRatio(for index: Int) -> Double {
        let value = viewModel.dailyMinutes[index]
        let max = viewModel.maxDailyMinutes
        if max <= 0 { return 0.05 }
        return Double(value) / Double(Swift.max(max, 1))
    }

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
        .sheet(isPresented: $showWeightPicker) {
            weightPickerSheet
                .presentationDetents([.height(240)])
        }
    }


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


    private var weightSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Current Weight")
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.4))
            HStack(alignment: .firstTextBaseline) {
                Text("\(viewModel.currentWeightKg, specifier: "%.1f") kg")
                    .font(.system(size: 34, weight: .black))
                    .foregroundStyle(.white)
                    .kerning(-1)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        draftWeight = viewModel.currentWeightKg
                        showWeightPicker = true
                    }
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


    private var barChart: some View {
        HStack(alignment: .bottom, spacing: 5) {
            ForEach(0..<7, id: \.self) { index in
                let minutes = viewModel.dailyMinutes[index]
                BarColumn(
                    label: weekdayLabels[index],
                    heightRatio: max(heightRatio(for: index), 0.05),
                    isActive: index == activeIndex,
                    tooltip: minutes > 0 ? "\(minutes) min" : nil
                )
            }
        }
        .frame(height: 120)
    }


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

            ForEach(Array(viewModel.categoryProgress.enumerated()), id: \.element.id) { index, goal in
                GoalRow(
                    emoji: goal.emoji,
                    iconBg: goal.iconBg,
                    name: goal.name,
                    sub: goal.sub,
                    progress: goal.progress,
                    color: goal.color
                )
                if index < viewModel.categoryProgress.count - 1 {
                    dividerLine
                }
            }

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

    private var weightPickerSheet: some View {
        VStack(spacing: 18) {
            Text("Update Weight")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color.gymDark)

            Stepper(value: $draftWeight, in: 30...200, step: 0.5) {
                Text("\(draftWeight, specifier: "%.1f") kg")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.gymDark)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 14))

            Button {
                viewModel.currentWeightKg = draftWeight
                showWeightPicker = false
            } label: {
                Text("Save")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.gymDark, in: RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.gymSurface.ignoresSafeArea())
        .onAppear {
            draftWeight = viewModel.currentWeightKg
        }
    }
}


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


private struct BarColumn: View {
    let label: String
    let heightRatio: Double
    let isActive: Bool
    let tooltip: String?

    var body: some View {
        VStack(spacing: 6) {
            ZStack(alignment: .top) {
                if let tooltip {
                    Text(tooltip)
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(isActive ? Color.gymGreen : Color.white.opacity(0.3), in: Capsule())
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
            WorkoutRoutine.self, RoutineExercise.self, RecentSearch.self,
            UserProfile.self
        ], inMemory: true)
}
