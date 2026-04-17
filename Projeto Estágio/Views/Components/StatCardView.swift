// GymApp — StatCardView.swift

import SwiftUI

struct StatCardView: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(icon)
                .font(.system(size: 18))

            Text(value)
                .font(.system(size: 20, weight: .black))
                .foregroundStyle(Color.gymDark)

            Text(label)
                .font(.system(size: 9, weight: .regular))
                .foregroundStyle(Color(hex: "#AAAAAA"))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 2, y: 1)
    }
}

#Preview {
    HStack(spacing: 8) {
        StatCardView(icon: "🏋️", value: "12", label: "Sessions")
        StatCardView(icon: "⏱", value: "340", label: "Active Min")
        StatCardView(icon: "⚡", value: "2.4k", label: "Kcal")
    }
    .padding()
    .background(Color.gymSurface)
}
