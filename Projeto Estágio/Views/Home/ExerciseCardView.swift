// GymApp — ExerciseCardView.swift

import SwiftUI
import SwiftData

struct ExerciseCardView: View {
    let exercise: Exercise
    let categoryName: String

    private var categoryColor: Color {
        switch categoryName.lowercased() {
        case "abs": return .accentRed
        case "arms": return .accentBlue
        case "back": return .accentGreen
        case "chest": return .accentRed
        case "legs": return .accentGold
        case "shoulders": return .accentBlue
        case "calves": return .accentGreen
        case "cardio": return .accentGold
        default: return .accentBlue
        }
    }

    private var categoryEmoji: String {
        switch categoryName.lowercased() {
        case "abs": return "🔥"
        case "arms": return "💪"
        case "back": return "🏋️"
        case "chest": return "🫁"
        case "legs": return "🦵"
        case "shoulders": return "🤸"
        case "calves": return "🦶"
        case "cardio": return "❤️"
        default: return "⚡"
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(categoryColor.opacity(0.12))
                    .frame(width: 52, height: 52)
                Text(categoryEmoji)
                    .font(.system(size: 24))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Exercise #\(exercise.id)")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.backgroundDark)

                HStack(spacing: 6) {
                    Text(categoryName)
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(categoryColor)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(categoryColor.opacity(0.12))
                        .clipShape(Capsule())

                    if !exercise.muscles.isEmpty {
                        Text("\(exercise.muscles.count) muscles")
                            .font(.system(size: 10, weight: .regular))
                            .foregroundStyle(.gray)
                    }
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.gray.opacity(0.5))
        }
        .padding(14)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 3, y: 2)
    }
}

#Preview {
    ExerciseCardView(
        exercise: Exercise(id: 1, uuid: "abc", created: "", category: 10, muscles: [1, 2], musclesSecondary: [], equipment: []),
        categoryName: "Abs"
    )
    .padding()
}
