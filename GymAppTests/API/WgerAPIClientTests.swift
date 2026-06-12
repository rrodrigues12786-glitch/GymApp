// GymAppTests — WgerAPIClientTests.swift
import Testing
import Foundation
@testable import Projeto_Estágio

@Suite(.serialized)
struct WgerAPIClientTests {

    private func makeClient() -> WgerAPIClient {
        // Reset handler at the start of every test to avoid state bleed.
        MockURLProtocol.requestHandler = nil
        return WgerAPIClient(session: .mock)
    }

    private static func mockResponse(json: String, statusCode: Int = 200) -> (HTTPURLResponse, Data) {
        let url = URL(string: "https://wger.de")!
        let response = HTTPURLResponse(url: url, statusCode: statusCode,
                                       httpVersion: nil, headerFields: nil)!
        return (response, Data(json.utf8))
    }

    // MARK: fetchCategories

    @Test func fetchCategories_returnsDecodedList() async throws {
        let client = makeClient()
        MockURLProtocol.requestHandler = { _ in
            Self.mockResponse(json: """
            {"count":2,"next":null,"previous":null,
             "results":[{"id":1,"name":"Arms"},{"id":2,"name":"Legs"}]}
            """)
        }
        let categories = try await client.fetchCategories()
        #expect(categories.count == 2)
        #expect(categories[0].name == "Arms")
    }

    // MARK: fetchMuscles

    @Test func fetchMuscles_returnsDecodedList() async throws {
        let client = makeClient()
        MockURLProtocol.requestHandler = { _ in
            Self.mockResponse(json: """
            {"count":1,"next":null,"previous":null,
             "results":[{"id":1,"name":"Biceps","name_en":"Biceps",
                          "is_front":true,"image_url_main":null,"image_url_secondary":null}]}
            """)
        }
        let muscles = try await client.fetchMuscles()
        #expect(muscles.count == 1)
        #expect(muscles[0].isFront == true)
    }

    // MARK: pagination

    @Test func fetchExercises_includesPageOffset() async throws {
        let client = makeClient()
        let box = URLCaptureBox()
        MockURLProtocol.requestHandler = { request in
            box.url = request.url
            return Self.mockResponse(json: """
            {"count":100,"next":"?offset=20","previous":null,"results":[]}
            """)
        }
        _ = try await client.fetchExercises(page: 2, language: 2)
        let captured = box.url
        #expect(captured?.query?.contains("offset=20") == true)
        #expect(captured?.query?.contains("language=2") == true)
    }

    // MARK: HTTP error

    @Test func fetch_throwsHTTPError_onNon2xxStatus() async {
        let client = makeClient()
        MockURLProtocol.requestHandler = { _ in
            Self.mockResponse(json: "", statusCode: 404)
        }
        do {
            _ = try await client.fetchCategories()
            Issue.record("Expected an error but none was thrown")
        } catch let error as WgerAPIError {
            if case .httpError(let code) = error {
                #expect(code == 404)
            } else {
                Issue.record("Wrong error type: \(error)")
            }
        } catch {
            Issue.record("Unexpected non-WgerAPIError: \(error)")
        }
    }

    // MARK: Decoding error

    @Test func fetch_throwsDecodingError_onMalformedJSON() async {
        let client = makeClient()
        MockURLProtocol.requestHandler = { _ in
            Self.mockResponse(json: "NOT JSON AT ALL")
        }
        do {
            _ = try await client.fetchCategories()
            Issue.record("Expected decoding error")
        } catch let error as WgerAPIError {
            if case .decodingError = error { /* expected */ }
            else { Issue.record("Wrong error: \(error)") }
        } catch {
            Issue.record("Unexpected non-WgerAPIError: \(error)")
        }
    }

    // MARK: fetchExerciseInfo URL

    @Test func fetchExerciseInfo_constructsCorrectURL() async throws {
        let client = makeClient()
        let box = URLCaptureBox()
        MockURLProtocol.requestHandler = { request in
            box.url = request.url
            return Self.mockResponse(json: """
            {"id":203,"category":{"id":8,"name":"Chest"},
             "muscles":[],"muscles_secondary":[],"equipment":[],"images":[],
             "translations":[{"id":1,"name":"Bench Press","description":"","language":2,"exercise":203}]}
            """)
        }
        _ = try await client.fetchExerciseInfo(id: 203)
        #expect(box.url?.absoluteString.contains("/exerciseinfo/203/") == true)
    }

    // MARK: fetchVideos URL + decoding

    @Test func fetchVideos_filtersByExercise() async throws {
        let client = makeClient()
        let box = URLCaptureBox()
        MockURLProtocol.requestHandler = { request in
            box.url = request.url
            return Self.mockResponse(json: """
            {"count":1,"next":null,"previous":null,"results":[
              {"id":1,"uuid":"abc","exercise":512,
               "video":"https://wger.de/media/exercise-video/512/clip.MOV",
               "is_main":true,"license":2,"license_author":"Goulart"}
            ]}
            """)
        }
        let videos = try await client.fetchVideos(exerciseBaseId: 512)
        #expect(videos.count == 1)
        #expect(videos[0].exercise == 512)
        #expect(box.url?.query?.contains("exercise=512") == true)
        #expect(box.url?.absoluteString.contains("/video/") == true)
    }
}

/// Tiny reference-typed box so closures can write back the captured URL
/// without violating Swift 6's `Sendable` rules for `inout` captures.
final class URLCaptureBox: @unchecked Sendable {
    var url: URL?
}
