import Foundation
import SwiftData

@Model class SavedExercise {
    var baseId: Int
    var name: String
    var categoryName: String
    var imageURL: String?
    var isFavourite: Bool
    var savedAt: Date

    init(baseId: Int, name: String, categoryName: String, imageURL: String? = nil, isFavourite: Bool = false, savedAt: Date = Date()) {
        self.baseId = baseId
        self.name = name
        self.categoryName = categoryName
        self.imageURL = imageURL
        self.isFavourite = isFavourite
        self.savedAt = savedAt
    }
}

@Model class WorkoutRoutine {
    var name: String
    var colorHex: String
    var createdAt: Date
    @Relationship(deleteRule: .cascade) var exercises: [RoutineExercise]

    init(name: String, colorHex: String, createdAt: Date = Date(), exercises: [RoutineExercise] = []) {
        self.name = name
        self.colorHex = colorHex
        self.createdAt = createdAt
        self.exercises = exercises
    }
}

@Model class RoutineExercise {
    var exerciseBaseId: Int
    var exerciseName: String
    var sets: Int
    var reps: Int
    var weight: Double
    var order: Int
    var isCompleted: Bool

    init(exerciseBaseId: Int, exerciseName: String, sets: Int = 3, reps: Int = 10, weight: Double = 0, order: Int = 0, isCompleted: Bool = false) {
        self.exerciseBaseId = exerciseBaseId
        self.exerciseName = exerciseName
        self.sets = sets
        self.reps = reps
        self.weight = weight
        self.order = order
        self.isCompleted = isCompleted
    }
}

@Model class WorkoutLog {
    var date: Date
    var durationMinutes: Int
    var kcalBurned: Int
    var routineName: String

    init(date: Date = Date(), durationMinutes: Int = 0, kcalBurned: Int = 0, routineName: String = "") {
        self.date = date
        self.durationMinutes = durationMinutes
        self.kcalBurned = kcalBurned
        self.routineName = routineName
    }
}

@Model class Achievement {
    @Attribute(.unique) var id: String
    var title: String
    var descriptionText: String
    var icon: String
    var threshold: Int
    var current: Int
    var unlockedAt: Date?

    init(id: String, title: String, descriptionText: String, icon: String, threshold: Int, current: Int = 0, unlockedAt: Date? = nil) {
        self.id = id
        self.title = title
        self.descriptionText = descriptionText
        self.icon = icon
        self.threshold = threshold
        self.current = current
        self.unlockedAt = unlockedAt
    }
}

@Model class UserProfile {
    var name: String
    var tagline: String
    @Attribute(.externalStorage) var avatarImageData: Data?
    var createdAt: Date

    init(name: String = "", tagline: String = "Fitness enthusiast", avatarImageData: Data? = nil, createdAt: Date = Date()) {
        self.name = name
        self.tagline = tagline
        self.avatarImageData = avatarImageData
        self.createdAt = createdAt
    }

    /// First letter of the name, uppercased, for the fallback avatar. Falls back to "?".
    var initial: String {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? "?" : String(trimmed.prefix(1)).uppercased()
    }
}

@Model class RecentSearch {
    var term: String
    var date: Date

    init(term: String, date: Date = Date()) {
        self.term = term
        self.date = date
    }
}
