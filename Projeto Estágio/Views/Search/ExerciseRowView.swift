// GymApp — ExerciseRowView.swift

import SwiftUI
import SwiftData

struct ExerciseRowView: View {
    let exercise: Exercise
    var categoryName: String = "Other"

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.accentBlue.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.system(size: 18))
                    .foregroundStyle(Color.accentBlue)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Exercise #\(exercise.id)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.backgroundDark)

                Text(categoryName)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(.gray)
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ExerciseRowView(
        exercise: Exercise(id: 42, uuid: "abc", created: "", category: 10, muscles: [], musclesSecondary: [], equipment: []),
        categoryName: "Chest"
    )
    .padding()
}
