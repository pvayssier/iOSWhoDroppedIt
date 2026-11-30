import Foundation
import Core
import Networking

public final class HTTPMusicSearchRepository: MusicSearchRepository {
    private let http: HTTPClient

    public init(http: HTTPClient) {
        self.http = http
    }

    public func search(query: String, provider: MusicProvider?, limit: Int) async throws -> [Track] {
        var params: [URLQueryItem] = [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "limit", value: "\(limit)"),
        ]
        if let provider {
            params.append(URLQueryItem(name: "provider", value: provider.rawValue))
        }

        let endpoint = HTTPEndpoint(path: "music/search", queryItems: params)
        let dtos = try await http.send(endpoint, as: [NormalizedTrackDTO].self)
        return dtos.compactMap(Self.map)
    }

    private static func map(_ dto: NormalizedTrackDTO) -> Track? {
        guard let preview = URL(string: dto.previewUrl), !dto.previewUrl.isEmpty else { return nil }
        let provider = MusicProvider(rawValue: dto.provider) ?? .deezer
        return Track(
            id: dto.id,
            title: dto.title,
            artist: dto.artist,
            albumCoverURL: URL(string: dto.albumCover),
            previewURL: preview,
            durationSec: dto.durationSec,
            isrc: dto.isrc,
            provider: provider
        )
    }
}
