// GymApp — CategoryChipView.swift

import SwiftUI

struct CategoryChipView: View {
    let name: String
    let isSelected: Bool
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            Text(name)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(isSelected ? .white : Color(hex: "#555555"))
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.gymDark : Color.white)
                )
                .overlay(
                    Capsule()
                        .stroke(isSelected ? Color.clear : Color(hex: "#E0E0E0"), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack(spacing: 6) {
        CategoryChipView(name: "All", isSelected: true)
        CategoryChipView(name: "Chest", isSelected: false)
        CategoryChipView(name: "Arms", isSelected: false)
    }
    .padding()
    .background(Color.gymSurface)
}
