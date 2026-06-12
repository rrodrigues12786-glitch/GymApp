import SwiftUI
import SwiftData

struct AchievementBadgeView: View {
    let achievement: Achievement

    private var isUnlocked: Bool { achievement.unlockedAt != nil }
    private var progress: Double {
        guard achievement.threshold > 0 else { return 0 }
        return min(Double(achievement.current) / Double(achievement.threshold), 1.0)
    }

    private var tileColor: Color {
        switch achievement.id {
        case "first_blood": return .gymRed
        case "streak_3":    return .gymGold
        case "week_warrior":return .gymGreen
        case "grind_30":    return .gymBlue
        default:            return .gymDark
        }
    }

    private var displayIcon: String {
        let trimmed = achievement.icon.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? "🏅" : trimmed
    }

    var body: some View {
        VStack(spacing: 6) {
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(tileColor.opacity(isUnlocked ? 1 : 0.45))
                    .frame(width: 52, height: 52)
                    .overlay(
                        Text(displayIcon)
                            .font(.system(size: 24))
                    )

                Circle()
                    .fill(isUnlocked ? Color.gymGold : Color(hex: "#888888"))
                    .frame(width: 16, height: 16)
                    .overlay(
                        Image(systemName: isUnlocked ? "star.fill" : "lock.fill")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(.white)
                    )
                    .offset(x: 4, y: -4)
            }

            Text(achievement.title)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(isUnlocked ? Color.gymDark : Color(hex: "#999999"))
                .lineLimit(1)

            if !isUnlocked {
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(hex: "#EEEEEE"))
                        .frame(height: 3)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.gymGold)
                        .frame(width: 52 * progress, height: 3)
                }
                .frame(width: 52)
            } else {
                Color.clear.frame(height: 3)
            }
        }
        .frame(width: 64)
    }
}

#Preview {
    HStack(spacing: 8) {
        AchievementBadgeView(achievement: Achievement(id: "first_blood", title: "First Blood", descriptionText: "", icon: "🥊", threshold: 1, current: 1, unlockedAt: Date()))
        AchievementBadgeView(achievement: Achievement(id: "week_warrior", title: "Week Warrior", descriptionText: "", icon: "⚔️", threshold: 7, current: 3))
    }
    .padding()
    .background(Color.gymSurface)
}
