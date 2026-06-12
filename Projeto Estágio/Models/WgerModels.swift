import Foundation

nonisolated struct PaginatedResponse<T: Decodable & Sendable>: Decodable, Sendable {
    let count: Int
    let next: String?
    let previous: String?
    let results: [T]
}

nonisolated struct ExerciseCategory: Decodable, Identifiable, Sendable {
    let id: Int
    let name: String
}

nonisolated struct Muscle: Decodable, Identifiable, Sendable {
    let id: Int
    let name: String
    let nameEn: String?
    let isFront: Bool
    let imageUrlMain: String?
    let imageUrlSecondary: String?

    enum CodingKeys: String, CodingKey {
        case id, name
        case nameEn = "name_en"
        case isFront = "is_front"
        case imageUrlMain = "image_url_main"
        case imageUrlSecondary = "image_url_secondary"
    }

    var displayName: String {
        if let nameEn, !nameEn.isEmpty { return nameEn }
        return name
    }
}

nonisolated struct Equipment: Decodable, Identifiable, Sendable {
    let id: Int
    let name: String
}

nonisolated struct Exercise: Decodable, Identifiable, Sendable {
    let id: Int
    let uuid: String
    let created: String
    let category: Int
    let muscles: [Int]
    let musclesSecondary: [Int]
    let equipment: [Int]

    enum CodingKeys: String, CodingKey {
        case id, uuid, created, category, muscles, equipment
        case musclesSecondary = "muscles_secondary"
    }
}

nonisolated struct ExerciseInfo: Decodable, Identifiable, Sendable {
    let id: Int
    let category: ExerciseCategory
    let muscles: [Muscle]
    let musclesSecondary: [Muscle]
    let equipment: [Equipment]
    let images: [ExerciseImage]
    let translations: [ExerciseTranslation]
    let videos: [ExerciseVideo]

    enum CodingKeys: String, CodingKey {
        case id, category, muscles, equipment, images, translations, videos
        case musclesSecondary = "muscles_secondary"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(Int.self, forKey: .id)
        self.category = try c.decode(ExerciseCategory.self, forKey: .category)
        self.muscles = try c.decodeIfPresent([Muscle].self, forKey: .muscles) ?? []
        self.musclesSecondary = try c.decodeIfPresent([Muscle].self, forKey: .musclesSecondary) ?? []
        self.equipment = try c.decodeIfPresent([Equipment].self, forKey: .equipment) ?? []
        self.images = try c.decodeIfPresent([ExerciseImage].self, forKey: .images) ?? []
        self.translations = try c.decodeIfPresent([ExerciseTranslation].self, forKey: .translations) ?? []
        self.videos = try c.decodeIfPresent([ExerciseVideo].self, forKey: .videos) ?? []
    }

    var name: String {
        translations.first(where: { $0.language == 2 })?.name
            ?? translations.first?.name
            ?? "Unknown Exercise"
    }

    var exerciseDescription: String {
        translations.first(where: { $0.language == 2 })?.description
            ?? translations.first?.description
            ?? ""
    }
}

nonisolated struct ExerciseImage: Decodable, Identifiable, Sendable {
    let id: Int
    let image: String
    let isMain: Bool

    enum CodingKeys: String, CodingKey {
        case id, image
        case isMain = "is_main"
    }
}

nonisolated struct ExerciseTranslation: Decodable, Identifiable, Sendable {
    let id: Int
    let name: String
    let description: String
    let language: Int
    let exercise: Int?
}

nonisolated struct ExerciseVideo: Decodable, Identifiable, Sendable {
    let id: Int
    let uuid: String
    let exercise: Int
    let video: String
    let isMain: Bool
    let licenseAuthor: String

    enum CodingKeys: String, CodingKey {
        case id, uuid, video, exercise
        case isMain = "is_main"
        case licenseAuthor = "license_author"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(Int.self, forKey: .id)
        self.uuid = try c.decodeIfPresent(String.self, forKey: .uuid) ?? ""
        self.exercise = try c.decodeIfPresent(Int.self, forKey: .exercise) ?? 0
        self.video = try c.decodeIfPresent(String.self, forKey: .video) ?? ""
        self.isMain = try c.decodeIfPresent(Bool.self, forKey: .isMain) ?? false
        self.licenseAuthor = try c.decodeIfPresent(String.self, forKey: .licenseAuthor) ?? ""
    }

    /// Direct-playable URL for the media file. wger serves H.265 MOVs from
    /// `https://wger.de/media/exercise-video/...`. Returns nil for YouTube
    /// links (use `embedURLString` for those).
    var playableURL: URL? {
        guard !video.isEmpty, let url = URL(string: video) else { return nil }
        if (url.host?.contains("youtube.") ?? false) || (url.host?.contains("youtu.be") ?? false) {
            return nil
        }
        return url
    }

    /// Converts a YouTube watch URL (`https://www.youtube.com/watch?v=XYZ`) into an embeddable URL.
    /// Returns nil if the URL is not a recognisable YouTube watch link.
    var embedURLString: String? {
        guard let url = URL(string: video),
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        else { return nil }
        if let v = components.queryItems?.first(where: { $0.name == "v" })?.value, !v.isEmpty {
            return "https://www.youtube.com/embed/\(v)?playsinline=1&rel=0&modestbranding=1"
        }
        // Support short youtu.be/<id> links as a graceful extra.
        if (components.host?.contains("youtu.be") ?? false) {
            let id = components.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            if !id.isEmpty {
                return "https://www.youtube.com/embed/\(id)?playsinline=1&rel=0&modestbranding=1"
            }
        }
        return nil
    }
}
