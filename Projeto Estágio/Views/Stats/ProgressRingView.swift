// GymApp — ProgressRingView.swift

import SwiftUI

struct ProgressRingView: View {
    let progress: Double
    var color: Color = .gymRed
    var size: CGFloat = 40
    var strokeWidth: CGFloat = 4.5
    var showLabel: Bool = false

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color(hex: "#EEEEEE"), lineWidth: strokeWidth)

            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(color, style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.6), value: progress)

            if showLabel {
                Text("\(Int(min(max(progress, 0), 1) * 100))%")
                    .font(.system(size: size <= 40 ? 8 : 10, weight: .bold))
                    .foregroundStyle(Color.gymDark)
            }
        }
        .frame(width: size, height: size)
    }
}

#Preview {
    HStack(spacing: 20) {
        ProgressRingView(progress: 0.3, color: .gymRed, size: 34, strokeWidth: 4)
        ProgressRingView(progress: 0.65, color: .gymBlue, size: 40, strokeWidth: 4.5, showLabel: true)
        ProgressRingView(progress: 0.85, color: .gymGreen, size: 50, strokeWidth: 5, showLabel: true)
    }
    .padding()
    .background(Color.gymSurface)
}
