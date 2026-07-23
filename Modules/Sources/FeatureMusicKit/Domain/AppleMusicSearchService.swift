import Foundation

/// Contrat de recherche Apple Music — abstraction qui ne fuit pas le SDK MusicKit
/// pour que les ViewModels restent testables sans MusicKit.
public protocol AppleMusicSearchService: Sendable {
    func search(query: String, limit: Int) async throws -> [AppleMusicTrack]
}

public struct AppleMusicTrack: Sendable, Equatable, Identifiable {
    public let id: String
    public let isrc: String
    public let title: String
    public let artist: String
    public let albumCoverURL: URL?
    public let previewURL: URL?
    public let durationSec: Int

    public init(
        id: String,
        isrc: String,
        title: String,
        artist: String,
        albumCoverURL: URL?,
        previewURL: URL?,
        durationSec: Int
    ) {
        self.id = id
        self.isrc = isrc
        self.title = title
        self.artist = artist
        self.albumCoverURL = albumCoverURL
        self.previewURL = previewURL
        self.durationSec = durationSec
    }
}
