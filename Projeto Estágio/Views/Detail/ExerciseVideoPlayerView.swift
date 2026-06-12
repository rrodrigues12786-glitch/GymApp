// GymApp — ExerciseVideoPlayerView.swift
import SwiftUI
import AVKit

/// Thin SwiftUI wrapper around `AVKit.VideoPlayer`. Plays the H.265 MOV files
/// wger hosts at `https://wger.de/media/exercise-video/...`. The companion
/// type `ExerciseVideoYouTubePlayerView` handles the rare YouTube watch link
/// via WKWebView fallback.
struct ExerciseVideoPlayerView: View {
    let url: URL
    @State private var player: AVPlayer?

    var body: some View {
        VideoPlayer(player: player)
            .onAppear {
                if player == nil {
                    player = AVPlayer(url: url)
                }
            }
            .onDisappear {
                player?.pause()
            }
    }
}
