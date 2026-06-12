// GymApp — ExerciseVideoCard.swift
import SwiftUI

struct ExerciseVideoCard: View {
    let video: ExerciseVideo

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            playerBody
                .frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: .black.opacity(0.06), radius: 3, y: 1)

            if !video.licenseAuthor.isEmpty {
                Text("Credit: \(video.licenseAuthor)")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 4)
            }
        }
    }

    @ViewBuilder
    private var playerBody: some View {
        if let url = video.playableURL {
            ExerciseVideoPlayerView(url: url)
        } else if let url = URL(string: video.video), !video.video.isEmpty {
            fallbackPlaceholder(openURL: url)
        } else {
            unavailablePlaceholder
        }
    }

    private func fallbackPlaceholder(openURL: URL) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.systemGray5))
            VStack(spacing: 8) {
                Image(systemName: "play.rectangle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(.secondary)
                Button {
                    UIApplication.shared.open(openURL)
                } label: {
                    Label("Open Video", systemImage: "arrow.up.right.square")
                        .font(.system(size: 12, weight: .semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.gymDark, in: Capsule())
                        .foregroundStyle(.white)
                }
            }
        }
    }

    private var unavailablePlaceholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.systemGray5))
            Image(systemName: "video.slash")
                .font(.system(size: 32))
                .foregroundStyle(.secondary)
        }
    }
}
