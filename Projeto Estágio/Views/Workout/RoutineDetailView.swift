import SwiftUI
import SwiftData

struct RoutineDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Bindable var routine: WorkoutRoutine

    private var sortedExercises: [RoutineExercise] {
        routine.exercises.sorted { $0.order < $1.order }
    }

    private var completedCount: Int {
        routine.exercises.filter(\.isCompleted).count
    }

    private var progress: Double {
        routine.exercises.isEmpty ? 0 : Double(completedCount) / Double(routine.exercises.count)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                heroCard
                    .padding(.horizontal, 14)
                    .padding(.top, 8)

                if sortedExercises.isEmpty {
                    emptyState
                        .padding(.horizontal, 14)
                        .padding(.top, 24)
                } else {
                    VStack(spacing: 10) {
                        ForEach(sortedExercises) { exercise in
                            NavigationLink {
                                ExerciseDetailView(exerciseId: exercise.exerciseBaseId)
                            } label: {
                                exerciseCard(exercise)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 14)
                }

                Color.clear.frame(height: 80)
            }
        }
        .background(Color.gymSurface.ignoresSafeArea())
        .navigationTitle(routine.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(role: .destructive) {
                    modelContext.delete(routine)
                    try? modelContext.save()
                    dismiss()
                } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(Color.gymRed)
                }
                .accessibilityLabel("Delete routine")
            }
        }
    }

    private var heroCard: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: routine.colorHex))
                .frame(width: 52, height: 52)
                .overlay(
                    Image(systemName: "figure.strengthtraining.traditional")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(.white)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(routine.name)
                    .font(.system(size: 16, weight: .heavy))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text("\(routine.exercises.count) exercises · \(Int(progress * 100))% done")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.55))

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.white.opacity(0.15))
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
            }
        }
        .padding(EdgeInsets(top: 14, leading: 14, bottom: 14, trailing: 14))
        .frame(maxWidth: .infinity)
        .background(Color.gymDark, in: RoundedRectangle(cornerRadius: 16))
    }

    private var emptyState: some View {
        VStack(spacing: 6) {
            Image(systemName: "figure.strengthtraining.traditional")
                .font(.system(size: 32))
                .foregroundStyle(Color(hex: "#AAAAAA"))
            Text("No exercises in this routine")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color.gymDark)
            Text("Edit the routine to add exercises.")
                .font(.system(size: 10))
                .foregroundStyle(Color(hex: "#AAAAAA"))
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 2, y: 1)
    }

    private func exerciseCard(_ exercise: RoutineExercise) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(exercise.exerciseName)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.gymDark)
                    .lineLimit(1)
                Text(metaString(exercise))
                    .font(.system(size: 10))
                    .foregroundStyle(Color(hex: "#AAAAAA"))
            }

            Spacer()

            Button {
                exercise.isCompleted.toggle()
                try? modelContext.save()
            } label: {
                ZStack {
                    Circle()
                        .fill(exercise.isCompleted ? Color.gymGreen : Color.gymSurface)
                        .frame(width: 30, height: 30)
                    Image(systemName: exercise.isCompleted ? "checkmark" : "circle")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(exercise.isCompleted ? .white : Color(hex: "#888888"))
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(exercise.isCompleted ? "Mark incomplete" : "Mark complete")
        }
        .padding(EdgeInsets(top: 11, leading: 12, bottom: 11, trailing: 12))
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 3, y: 1)
    }

    private func metaString(_ exercise: RoutineExercise) -> String {
        let weight = exercise.weight == 0
            ? "Bodyweight"
            : (exercise.weight == exercise.weight.rounded()
               ? "\(Int(exercise.weight)) kg"
               : String(format: "%.1f kg", exercise.weight))
        return "\(exercise.sets) × \(exercise.reps) · \(weight)"
    }
}
