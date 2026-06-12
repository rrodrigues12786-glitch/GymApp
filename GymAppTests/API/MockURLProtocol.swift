// GymAppTests — MockURLProtocol.swift
import Foundation

/// Intercepts URLSession traffic so tests can return canned responses
/// without ever hitting the real network. Install via `URLSession.mock`.
final class MockURLProtocol: URLProtocol, @unchecked Sendable {
    /// Set this before each test to control what the mock returns.
    /// Marked `nonisolated(unsafe)` to silence Swift 6 strict-concurrency
    /// warnings — tests are serial within a single suite, and we reset
    /// the handler at the start of every test.
    nonisolated(unsafe) static var requestHandler: (@Sendable (URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let handler = MockURLProtocol.requestHandler else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

extension URLSession {
    /// A `URLSession` whose only protocol class is `MockURLProtocol`.
    static var mock: URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        return URLSession(configuration: config)
    }
}
