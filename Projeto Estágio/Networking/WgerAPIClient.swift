import Foundation

nonisolated enum WgerAPIError: Error, LocalizedError, Sendable {
    case invalidURL
    case httpError(statusCode: Int)
    case decodingError(String)
    case networkError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .httpError(let statusCode):
            return "HTTP error: \(statusCode)"
        case .decodingError(let message):
            return "Decoding error: \(message)"
        case .networkError(let message):
            return "Network error: \(message)"
        }
    }
}

nonisolated enum WgerEndpoint: String, CaseIterable, Sendable {
    case exerciseCategory = "exercisecategory"
    case muscle = "muscle"
    case equipment = "equipment"
    case exercise = "exercise"
    case exerciseInfo = "exerciseinfo"

    var displayName: String {
        switch self {
        case .exerciseCategory: return "Exercise Categories"
        case .muscle: return "Muscles"
        case .equipment: return "Equipment"
        case .exercise: return "Exercises"
        case .exerciseInfo: return "Exercise Info"
        }
    }
}

final class WgerAPIClient: Sendable {
    static let shared = WgerAPIClient()

    private let baseURL = "https://wger.de/api/v2"
    private let session: URLSession
    private let decoder: JSONDecoder

    nonisolated init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
    }

    private nonisolated func buildURL(endpoint: WgerEndpoint, queryItems: [URLQueryItem] = [], page: Int? = nil) throws -> URL {
        var components = URLComponents(string: "\(baseURL)/\(endpoint.rawValue)/")!
        var items = queryItems
        items.append(URLQueryItem(name: "format", value: "json"))
        if let page {
            items.append(URLQueryItem(name: "offset", value: String((page - 1) * 20)))
            items.append(URLQueryItem(name: "limit", value: "20"))
        }
        components.queryItems = items
        guard let url = components.url else { throw WgerAPIError.invalidURL }
        return url
    }

    private nonisolated func fetch<T: Decodable & Sendable>(url: URL) async throws -> T {
        let (data, response) = try await session.data(from: url)

        if let httpResponse = response as? HTTPURLResponse,
           !(200...299).contains(httpResponse.statusCode) {
            throw WgerAPIError.httpError(statusCode: httpResponse.statusCode)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw WgerAPIError.decodingError(error.localizedDescription)
        }
    }

    // MARK: - Public API

    nonisolated func fetchCategories() async throws -> [ExerciseCategory] {
        let url = try buildURL(endpoint: .exerciseCategory)
        let response: PaginatedResponse<ExerciseCategory> = try await fetch(url: url)
        return response.results
    }

    nonisolated func fetchMuscles() async throws -> [Muscle] {
        let url = try buildURL(endpoint: .muscle)
        let response: PaginatedResponse<Muscle> = try await fetch(url: url)
        return response.results
    }

    nonisolated func fetchEquipment() async throws -> [Equipment] {
        let url = try buildURL(endpoint: .equipment)
        let response: PaginatedResponse<Equipment> = try await fetch(url: url)
        return response.results
    }

    nonisolated func fetchExercises(page: Int = 1, language: Int = 2) async throws -> PaginatedResponse<Exercise> {
        let url = try buildURL(
            endpoint: .exercise,
            queryItems: [URLQueryItem(name: "language", value: String(language))],
            page: page
        )
        return try await fetch(url: url)
    }

    nonisolated func fetchExerciseInfo(id: Int) async throws -> ExerciseInfo {
        var components = URLComponents(string: "\(baseURL)/exerciseinfo/\(id)/")!
        components.queryItems = [URLQueryItem(name: "format", value: "json")]
        guard let url = components.url else { throw WgerAPIError.invalidURL }
        return try await fetch(url: url)
    }
}
