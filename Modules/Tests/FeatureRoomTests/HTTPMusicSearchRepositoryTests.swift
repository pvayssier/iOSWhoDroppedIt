import Testing
import Foundation
import Core
import Networking
@testable import FeatureRoom

private final class StubHTTPClient: HTTPClient, @unchecked Sendable {
    var responseJSON = "[]"
    var error: Error?
    private(set) var endpoints: [HTTPEndpoint] = []

    func send<Response: Decodable & Sendable>(_ endpoint: HTTPEndpoint, as: Response.Type) async throws -> Response {
        endpoints.append(endpoint)
        if let error { throw error }
        return try JSONDecoder().decode(Response.self, from: Data(responseJSON.utf8))
    }

    func send(_ endpoint: HTTPEndpoint) async throws {
        endpoints.append(endpoint)
    }
}

@Suite("HTTPMusicSearchRepository")
struct HTTPMusicSearchRepositoryTests {

    private static func trackJSON(id: String, previewUrl: String, provider: String = "DEEZER") -> String {
        """
        {"id":"\(id)","title":"Title \(id)","artist":"Artist","albumCover":"https://cdn.example.com/\(id).jpg",
         "previewUrl":"\(previewUrl)","durationSec":30,"isrc":"ISRC\(id)","provider":"\(provider)"}
        """
    }

    @Test("search builds the music/search endpoint with query, limit and provider")
    func buildsEndpoint() async throws {
        let http = StubHTTPClient()
        let repository = HTTPMusicSearchRepository(http: http)

        _ = try await repository.search(query: "daft punk", provider: .spotify, limit: 10)

        let endpoint = try #require(http.endpoints.first)
        #expect(endpoint.path == "music/search")
        #expect(endpoint.queryItems.contains(URLQueryItem(name: "query", value: "daft punk")))
        #expect(endpoint.queryItems.contains(URLQueryItem(name: "limit", value: "10")))
        #expect(endpoint.queryItems.contains(URLQueryItem(name: "provider", value: "SPOTIFY")))
    }

    @Test("search omits the provider parameter when none is given")
    func omitsProvider() async throws {
        let http = StubHTTPClient()
        let repository = HTTPMusicSearchRepository(http: http)

        _ = try await repository.search(query: "x", provider: nil, limit: 5)

        #expect(http.endpoints.first?.queryItems.contains { $0.name == "provider" } == false)
    }

    @Test("search maps tracks and drops the ones without a playable preview")
    func mapsAndFiltersTracks() async throws {
        let http = StubHTTPClient()
        http.responseJSON = "[" + [
            Self.trackJSON(id: "1", previewUrl: "https://cdn.example.com/1.mp3"),
            Self.trackJSON(id: "2", previewUrl: ""),
            Self.trackJSON(id: "3", previewUrl: "https://cdn.example.com/3.mp3", provider: "UNKNOWN"),
        ].joined(separator: ",") + "]"
        let repository = HTTPMusicSearchRepository(http: http)

        let tracks = try await repository.search(query: "x", provider: nil, limit: 5)

        #expect(tracks.map(\.id) == ["1", "3"])
        #expect(tracks.first?.isrc == "ISRC1")
        #expect(tracks.last?.provider == .deezer)
    }

    @Test("search propagates client errors")
    func propagatesErrors() async {
        let http = StubHTTPClient()
        http.error = AppError.network
        let repository = HTTPMusicSearchRepository(http: http)

        await #expect(throws: AppError.self) {
            _ = try await repository.search(query: "x", provider: nil, limit: 5)
        }
    }
}
