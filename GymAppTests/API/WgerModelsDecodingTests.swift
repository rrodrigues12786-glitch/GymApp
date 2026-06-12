// GymAppTests — WgerModelsDecodingTests.swift
import Testing
import Foundation
@testable import Projeto_Estágio

struct WgerModelsDecodingTests {

    // MARK: PaginatedResponse

    @Test func paginatedResponse_decodesCountAndResults() throws {
        let json = """
        {"count":2,"next":null,"previous":null,"results":[{"id":1,"name":"Arms"},{"id":2,"name":"Legs"}]}
        """
        let decoded = try JSONDecoder().decode(PaginatedResponse<ExerciseCategory>.self, from: Data(json.utf8))
        #expect(decoded.count == 2)
        #expect(decoded.results.count == 2)
        #expect(decoded.next == nil)
    }

    // MARK: ExerciseCategory

    @Test func exerciseCategory_decodesIdAndName() throws {
        let json = """
        {"id":10,"name":"Chest"}
        """
        let cat = try JSONDecoder().decode(ExerciseCategory.self, from: Data(json.utf8))
        #expect(cat.id == 10)
        #expect(cat.name == "Chest")
    }

    // MARK: Muscle

    @Test func muscle_decodesSnakeCaseKeys() throws {
        let json = """
        {"id":1,"name":"Bizeps","name_en":"Biceps","is_front":true,
         "image_url_main":"/img/muscles/main/muscle-1.svg","image_url_secondary":null}
        """
        let m = try JSONDecoder().decode(Muscle.self, from: Data(json.utf8))
        #expect(m.nameEn == "Biceps")
        #expect(m.isFront == true)
        #expect(m.displayName == "Biceps")     // prefers nameEn
    }

    @Test func muscle_displayName_fallsBackToName_whenNameEnIsNil() throws {
        let json = """
        {"id":2,"name":"Trizeps","name_en":null,"is_front":false,
         "image_url_main":null,"image_url_secondary":null}
        """
        let m = try JSONDecoder().decode(Muscle.self, from: Data(json.utf8))
        #expect(m.displayName == "Trizeps")
    }

    // MARK: Exercise

    @Test func exercise_decodesMuscleLists() throws {
        let json = """
        {"id":203,"uuid":"abc","created":"2023-01-01","category":8,
         "muscles":[1,2],"muscles_secondary":[3],"equipment":[3]}
        """
        let ex = try JSONDecoder().decode(Exercise.self, from: Data(json.utf8))
        #expect(ex.muscles == [1, 2])
        #expect(ex.musclesSecondary == [3])
        #expect(ex.equipment == [3])
    }

    // MARK: ExerciseInfo

    @Test func exerciseInfo_name_prefersEnglishTranslation() throws {
        let json = """
        {
          "id": 203,
          "category": {"id":8,"name":"Chest"},
          "muscles": [], "muscles_secondary": [], "equipment": [], "images": [],
          "translations": [
            {"id":1,"name":"Übung","description":"","language":4,"exercise":203},
            {"id":2,"name":"Bench Press","description":"Classic lift","language":2,"exercise":203}
          ]
        }
        """
        let info = try JSONDecoder().decode(ExerciseInfo.self, from: Data(json.utf8))
        #expect(info.name == "Bench Press")
        #expect(info.exerciseDescription == "Classic lift")
    }

    @Test func exerciseInfo_name_fallsBackToFirstTranslation() throws {
        let json = """
        {
          "id": 1,
          "category": {"id":1,"name":"Arms"},
          "muscles": [], "muscles_secondary": [], "equipment": [], "images": [],
          "translations": [
            {"id":10,"name":"Liegestütz","description":"","language":4,"exercise":1}
          ]
        }
        """
        let info = try JSONDecoder().decode(ExerciseInfo.self, from: Data(json.utf8))
        #expect(info.name == "Liegestütz")
    }

    @Test func exerciseInfo_decodesVideosArray_whenPresent() throws {
        let json = """
        {
          "id": 1,
          "category": {"id":1,"name":"Arms"},
          "muscles": [], "muscles_secondary": [], "equipment": [], "images": [],
          "translations": [],
          "videos": [
            {"id":1,"uuid":"v1","exercise":512,
             "video":"https://wger.de/media/exercise-video/512/file.MOV",
             "is_main":false,"license":2,"license_author":"Goulart"}
          ]
        }
        """
        let info = try JSONDecoder().decode(ExerciseInfo.self, from: Data(json.utf8))
        #expect(info.videos.count == 1)
        #expect(info.videos.first?.exercise == 512)
        #expect(info.videos.first?.playableURL?.absoluteString.hasSuffix(".MOV") == true)
        #expect(info.videos.first?.embedURLString == nil)
    }

    @Test func exerciseInfo_videos_defaultsToEmpty_whenMissing() throws {
        let json = """
        {
          "id": 1,
          "category": {"id":1,"name":"Arms"},
          "muscles": [], "muscles_secondary": [], "equipment": [], "images": [],
          "translations": []
        }
        """
        let info = try JSONDecoder().decode(ExerciseInfo.self, from: Data(json.utf8))
        #expect(info.videos.isEmpty)
    }

    // MARK: ExerciseTranslation

    @Test func exerciseTranslation_decodesAllFields() throws {
        let json = """
        {"id":5,"name":"Squat","description":"Leg exercise","language":2,"exercise":100}
        """
        let t = try JSONDecoder().decode(ExerciseTranslation.self, from: Data(json.utf8))
        #expect(t.language == 2)
        #expect(t.exercise == 100)
    }

    // MARK: ExerciseImage

    @Test func exerciseImage_decodesIsMain() throws {
        let json = """
        {"id":3,"image":"/images/exercise/3/foo.png","is_main":true}
        """
        let img = try JSONDecoder().decode(ExerciseImage.self, from: Data(json.utf8))
        #expect(img.isMain == true)
        #expect(img.image.contains("foo.png"))
    }

    // MARK: ExerciseVideo

    @Test func exerciseVideo_playableURL_forDirectMOV() throws {
        let json = """
        {"id":1,"uuid":"abc","exercise":512,
         "video":"https://wger.de/media/exercise-video/512/clip.MOV",
         "is_main":true,"license":2,"license_author":"Goulart"}
        """
        let v = try JSONDecoder().decode(ExerciseVideo.self, from: Data(json.utf8))
        #expect(v.exercise == 512)
        #expect(v.playableURL?.absoluteString == "https://wger.de/media/exercise-video/512/clip.MOV")
        #expect(v.embedURLString == nil)
        #expect(v.licenseAuthor == "Goulart")
    }

    @Test func exerciseVideo_embedURL_isBuiltFromYouTubeWatchLink() throws {
        let json = """
        {"id":99,"uuid":"abc","exercise":203,
         "video":"https://www.youtube.com/watch?v=dQw4w9WgXcQ",
         "is_main":true,"license":2,"license_author":"wger project"}
        """
        let v = try JSONDecoder().decode(ExerciseVideo.self, from: Data(json.utf8))
        #expect(v.embedURLString == "https://www.youtube.com/embed/dQw4w9WgXcQ?playsinline=1&rel=0&modestbranding=1")
        #expect(v.playableURL == nil)
    }
}
