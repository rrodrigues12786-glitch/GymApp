import SwiftUI
import SwiftData

struct LogWorkoutSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var routineName: String = ""
    @State private var durationMinutes: Int = 45
    @State private var kcalText: String = "300"

    var body: some View {
        VStack(spacing: 16) {
            header

            ScrollView {
                VStack(spacing: 12) {
                    fieldCard(title: "Routine") {
                        TextField("e.g. Push Day", text: $routineName)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color.gymDark)
                            .textFieldStyle(.plain)
                            .autocorrectionDisabled()
                    }

                    fieldCard(title: "Duration") {
                        HStack {
                            Text("\(durationMinutes) min")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(Color.gymDark)
                            Spacer()
                            Stepper("",
                                    value: $durationMinutes,
                                    in: 5...180,
                                    step: 5)
                                .labelsHidden()
                        }
                    }

                    fieldCard(title: "Calories burned") {
                        TextField("300", text: $kcalText)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color.gymDark)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.plain)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 4)
            }

            saveButton
                .padding(.horizontal, 14)
                .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.gymSurface.ignoresSafeArea())
    }

    private var header: some View {
        HStack {
            Button("Cancel") { dismiss() }
                .font(.system(size: 13))
                .foregroundStyle(Color(hex: "#999999"))
            Spacer()
            Text("Log Workout")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color.gymDark)
            Spacer()
            Color.clear.frame(width: 50)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }

    private func fieldCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Color(hex: "#999999"))
            content()
        }
        .padding(EdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
    }

    private var saveButton: some View {
        Button(action: save) {
            Text("Save")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(canSave ? Color.gymDark : Color.gymDark.opacity(0.4),
                            in: RoundedRectangle(cornerRadius: 14))
        }
        .disabled(!canSave)
    }

    private var canSave: Bool {
        !routineName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private func save() {
        let trimmedName = routineName.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }
        let kcal = Int(kcalText.trimmingCharacters(in: .whitespaces)) ?? 0

        let log = WorkoutLog(
            date: Date(),
            durationMinutes: durationMinutes,
            kcalBurned: kcal,
            routineName: trimmedName
        )
        modelContext.insert(log)
        try? modelContext.save()

        ProfileViewModel.checkAchievements(context: modelContext)
        try? modelContext.save()

        dismiss()
    }
}

#Preview {
    LogWorkoutSheet()
        .modelContainer(for: [
            WorkoutLog.self, Achievement.self, SavedExercise.self,
            WorkoutRoutine.self, RoutineExercise.self, RecentSearch.self
        ], inMemory: true)
}
