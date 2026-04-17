// GymApp — ImageCache.swift

import Foundation
import SwiftUI

final class ImageCache: @unchecked Sendable {
    static let shared = ImageCache()

    private let memoryCache = NSCache<NSString, PlatformImageWrapper>()
    private let cacheDirectory: URL

    nonisolated init() {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        cacheDirectory = caches.appendingPathComponent("GymAppImageCache", isDirectory: true)
        try? FileManager.default.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
        memoryCache.countLimit = 100
    }

    nonisolated func image(for url: URL) -> UIImage? {
        let key = cacheKey(for: url)
        if let wrapper = memoryCache.object(forKey: key as NSString) {
            return wrapper.image
        }
        let filePath = cacheDirectory.appendingPathComponent(key)
        if let data = try? Data(contentsOf: filePath),
           let image = UIImage(data: data) {
            memoryCache.setObject(PlatformImageWrapper(image: image), forKey: key as NSString)
            return image
        }
        return nil
    }

    nonisolated func store(_ image: UIImage, for url: URL) {
        let key = cacheKey(for: url)
        memoryCache.setObject(PlatformImageWrapper(image: image), forKey: key as NSString)
        let filePath = cacheDirectory.appendingPathComponent(key)
        if let data = image.jpegData(compressionQuality: 0.8) {
            try? data.write(to: filePath, options: .atomic)
        }
    }

    private nonisolated func cacheKey(for url: URL) -> String {
        url.absoluteString.data(using: .utf8)?.base64EncodedString() ?? url.lastPathComponent
    }
}

final class PlatformImageWrapper: @unchecked Sendable {
    let image: UIImage
    init(image: UIImage) { self.image = image }
}
