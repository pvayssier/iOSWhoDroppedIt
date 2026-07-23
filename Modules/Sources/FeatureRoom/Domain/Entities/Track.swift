import Foundation

/// Track normalisée — miroir du DTO backend `NormalizedTrackDto`.
/// Dans le Domain on garde une struct neutre (pas de Codable ici, c'est l'affaire de Data).
public struct Track: Sendable, Equatable, Identifiable {
    public let id: String
    public let title: String
    public let artist: String
    public let albumCoverURL: URL?
    public let previewURL: URL
    public let durationSec: Int
    public let isrc: String?
    public let provider: MusicProvider

    public init(
        id: String,
        title: String,
        artist: String,
        albumCoverURL: URL?,
        previewURL: URL,
        durationSec: Int,
        isrc: String?,
        provider: MusicProvider
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.albumCoverURL = albumCoverURL
        self.previewURL = previewURL
        self.durationSec = durationSec
        self.isrc = isrc
        self.provider = provider
    }
}

public enum MusicProvider: String, Sendable, Equatable {
    case deezer = "DEEZER"
    case spotify = "SPOTIFY"
    case appleMusic = "APPLE_MUSIC"
}
