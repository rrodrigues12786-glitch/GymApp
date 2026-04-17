// GymApp — Color+Hex.swift

import SwiftUI

extension Color {
    init(hex: String) {
        let trimmed = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: trimmed).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }

    // MARK: - Surfaces
    static let gymSurface     = Color(hex: "#F5F6F8")
    static let gymSurfaceDisc = Color.white
    static let gymDark        = Color(hex: "#1A1A2E")
    static let gymDarker      = Color(hex: "#111827")

    // MARK: - Accents
    static let gymRed   = Color(hex: "#E84C3D")
    static let gymGreen = Color(hex: "#27AE60")
    static let gymBlue  = Color(hex: "#3498DB")
    static let gymGold  = Color(hex: "#F39C12")

    // MARK: - Pastels (icon backgrounds)
    static let gymPastelRed    = Color(hex: "#FDEDEC")
    static let gymPastelBlue   = Color(hex: "#EBF5FB")
    static let gymPastelGreen  = Color(hex: "#D5F5E3")
    static let gymPastelYellow = Color(hex: "#FEF9E7")
    static let gymPastelOrange = Color(hex: "#FDE8C8")
    static let gymPastelPurple = Color(hex: "#E8D5F5")

    // MARK: - Aliases (backwards compatibility with existing ViewModels)
    static let backgroundDark = Color.gymDark
    static let accentRed      = Color.gymRed
    static let accentGreen    = Color.gymGreen
    static let accentBlue     = Color.gymBlue
    static let accentGold     = Color.gymGold
    static let surfaceLight   = Color.gymSurface
    static let cardBackground = Color.white
}
