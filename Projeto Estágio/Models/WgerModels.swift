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
    let nameEn: String
    let isFront: Bool
    let imageUrlMain: String
    let imageUrlSecondary: String

    enum CodingKeys: String, CodingKey {
        case id, name
        case nameEn = "name_en"
        case isFront = "is_front"
        case imageUrlMain = "image_url_main"
        case imageUrlSecondary = "image_url_secondary"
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

    enum CodingKeys: String, CodingKey {
        case id, category, muscles, equipment, images, translations
        case musclesSecondary = "muscles_secondary"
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
}
