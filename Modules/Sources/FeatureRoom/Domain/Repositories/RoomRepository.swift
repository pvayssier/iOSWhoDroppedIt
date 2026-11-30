import Foundation

@MainActor
public protocol RoomRepository: AnyObject {
    var session: RoomSession { get }

    func connect() async

    func disconnect()

    func createRoom(nickname: String) async throws
    func joinRoom(code: String, nickname: String) async throws
    func leaveRoom() async throws

    func setMaxTracks(code: String, max: Int) async throws
    func startPreparation(code: String) async throws

    func addTrack(_ track: TrackIngestionPayload, code: String) async throws
    func removeTrack(code: String, trackId: String) async throws
    func setReady(code: String, isReady: Bool) async throws

    func startGame(code: String) async throws

    func vote(code: String, forSocketId: String) async throws
    func nextRound(code: String) async throws

    func requestReplay(oldCode: String) async throws
}

public struct TrackIngestionPayload: Sendable, Equatable {
    public let providerTrackId: String?
    public let isrc: String?
    public let title: String
    public let artist: String
    public let albumCoverURL: URL?
    public let previewURL: URL?
    public let durationSec: Int?
    public let provider: MusicProvider

    public init(
        providerTrackId: String?,
        isrc: String?,
        title: String,
        artist: String,
        albumCoverURL: URL?,
        previewURL: URL?,
        durationSec: Int?,
        provider: MusicProvider
    ) {
        self.providerTrackId = providerTrackId
        self.isrc = isrc
        self.title = title
        self.artist = artist
        self.albumCoverURL = albumCoverURL
        self.previewURL = previewURL
        self.durationSec = durationSec
        self.provider = provider
    }
}
