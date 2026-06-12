import Foundation

actor ExerciseNameCache {
    static let shared = ExerciseNameCache()

    private var cache: [Int: String] = [:]
    private var imageCache: [Int: URL?] = [:]
    private var muscleImageCache: [Int: URL?] = [:]
    private var inFlight: Set<Int> = []

    private init() {}

    func cachedName(for id: Int) -> String? {
        cache[id]
    }

    func cachedImageURL(for id: Int) -> URL? {
        imageCache[id] ?? nil
    }

    func cachedMuscleImageURL(for id: Int) -> URL? {
        muscleImageCache[id] ?? nil
    }

    @discardableResult
    func name(for id: Int) async -> String {
        await load(id: id)
        return cache[id] ?? "Exercise #\(id)"
    }

    func imageURL(for id: Int) async -> URL? {
        await load(id: id)
        return imageCache[id] ?? nil
    }

    func muscleImageURL(for id: Int) async -> URL? {
        await load(id: id)
        return muscleImageCache[id] ?? nil
    }

    private func load(id: Int) async {
        if cache[id] != nil { return }
        if inFlight.contains(id) {
            try? await Task.sleep(nanoseconds: 500_000_000)
            return
        }
        inFlight.insert(id)
        defer { inFlight.remove(id) }

        if let info = try? await WgerAPIClient.shared.fetchExerciseInfo(id: id) {
            let name: String
            if let translation = info.translations.first(where: { $0.language == 2 }),
               !translation.name.trimmingCharacters(in: .whitespaces).isEmpty {
                name = translation.name
            } else if let any = info.translations.first(where: { !$0.name.trimmingCharacters(in: .whitespaces).isEmpty }) {
                name = any.name
            } else {
                name = "Exercise #\(id)"
            }
            cache[id] = name

            let main = info.images.first(where: { $0.isMain }) ?? info.images.first
            imageCache[id] = main.flatMap { Self.resolveMuscleURL($0.image) }

            if let muscle = info.muscles.first {
                muscleImageCache[id] = Self.resolveMuscleURL(muscle.imageUrlMain)
                    ?? URL(string: "https://wger.de/static/images/muscles/main/muscle-\(muscle.id).svg")
            } else {
                muscleImageCache[id] = nil
            }
        } else {
            cache[id] = "Exercise #\(id)"
            imageCache[id] = nil
            muscleImageCache[id] = nil
        }
    }

    private static func resolveMuscleURL(_ path: String?) -> URL? {
        guard let path, !path.isEmpty else { return nil }
        if path.hasPrefix("http") { return URL(string: path) }
        let base = "https://wger.de"
        let trimmed = path.hasPrefix("/") ? path : "/" + path
        return URL(string: base + trimmed)
    }

    func prefetch(ids: [Int]) async {
        let missing = ids.filter { cache[$0] == nil && !inFlight.contains($0) }
        for batch in missing.chunked(into: 5) {
            await withTaskGroup(of: Void.self) { group in
                for id in batch {
                    group.addTask { await self.load(id: id) }
                }
            }
        }
    }

    func prefetch(ids: [Int], onResolve: @Sendable @escaping (Int, String) async -> Void) async {
        let missing = ids.filter { cache[$0] == nil && !inFlight.contains($0) }
        for batch in missing.chunked(into: 5) {
            await withTaskGroup(of: Void.self) { group in
                for id in batch {
                    group.addTask {
                        let resolved = await self.name(for: id)
                        await onResolve(id, resolved)
                    }
                }
            }
        }
        for id in ids {
            if let cached = cache[id] {
                await onResolve(id, cached)
            }
        }
    }
}

extension Array {
    func chunked(into size: Int) -> [[Element]] {
        guard size > 0 else { return [self] }
        return stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}
