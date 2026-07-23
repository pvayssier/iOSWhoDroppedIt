import Foundation

/// Données minimales d'une track en cours de lecture, transportées entre
/// features (Room → Game) via les routes. Placée dans Core pour éviter une
/// dépendance entre FeatureRoom et FeatureGame.
public struct PlayingTrackInfo: Hashable, Sendable {
    public let trackId: String
    public let title: String
    public let artist: String
    public let albumCoverURL: URL?
    public let previewURL: URL

    public init(
        trackId: String,
        title: String,
        artist: String,
        albumCoverURL: URL?,
        previewURL: URL
    ) {
        self.trackId = trackId
        self.title = title
        self.artist = artist
        self.albumCoverURL = albumCoverURL
        self.previewURL = previewURL
    }
}
