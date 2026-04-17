// GymApp — RoutineCardView.swift

import SwiftUI

struct RoutineCardView: View {
    let name: String
    let meta: String
    let progress: Double
    let color: Color
    let emoji: String
    let pastel: Color

    var body: some View {
        HStack(spacing: 11) {
            RoundedRectangle(cornerRadius: 12)
                .fill(pastel)
                .frame(width: 42, height: 42)
                .overlay(Text(emoji).font(.system(size: 20)))

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.gymDark)
                Text(meta)
                    .font(.system(size: 10))
                    .foregroundStyle(Color(hex: "#AAAAAA"))
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(hex: "#F0F0F0"))
                        .frame(height: 4)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(color)
                        .frame(height: 4)
                        .scaleEffect(x: min(max(progress, 0), 1), anchor: .leading)
                }
                .padding(.top, 4)
            }

            Spacer()

            Text("\(Int(progress * 100))%")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(Color(hex: "#555555"))
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(Color.gymSurface, in: Capsule())
        }
        .padding(EdgeInsets(top: 13, leading: 14, bottom: 13, trailing: 14))
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 3, y: 1)
    }
}

#Preview {
    VStack(spacing: 8) {
        RoutineCardView(name: "Workout A — Push", meta: "6 exercises", progress: 0.65, color: .gymRed, emoji: "🔥", pastel: .gymPastelRed)
        RoutineCardView(name: "Workout B — Pull", meta: "5 exercises", progress: 0.80, color: .gymBlue, emoji: "💪", pastel: .gymPastelBlue)
    }
    .padding()
    .background(Color.gymSurface)
}
