import Foundation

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
