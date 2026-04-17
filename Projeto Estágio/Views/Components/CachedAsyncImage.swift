// GymApp — CachedAsyncImage.swift

import SwiftUI

struct CachedAsyncImage: View {
    let url: URL?
    var contentMode: ContentMode = .fill

    @State private var image: UIImage?
    @State private var isLoading = false

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            } else if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.gray.opacity(0.1))
            } else {
                placeholder
            }
        }
        .task(id: url) {
            await loadImage()
        }
    }

    private var placeholder: some View {
        ZStack {
            Color.gray.opacity(0.1)
            Image(systemName: "figure.strengthtraining.traditional")
                .font(.title2)
                .foregroundStyle(.gray.opacity(0.4))
        }
    }

    private func loadImage() async {
        guard let url else { return }

        if let cached = ImageCache.shared.image(for: url) {
            self.image = cached
            return
        }

        isLoading = true
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            if let downloaded = UIImage(data: data) {
                ImageCache.shared.store(downloaded, for: url)
                self.image = downloaded
            }
        } catch {
            // Silently fail — placeholder stays visible
        }
        isLoading = false
    }
}

#Preview {
    CachedAsyncImage(url: nil)
        .frame(width: 100, height: 100)
        .clipShape(RoundedRectangle(cornerRadius: 14))
}
