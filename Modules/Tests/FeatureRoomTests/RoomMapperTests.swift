import Testing
import Foundation
@testable import FeatureRoom

@Suite("RoomMapper")
struct RoomMapperTests {

    // MARK: - Room / Player

    @Test("RoomSnapshot → Room applique les valeurs par défaut")
    func mapsSnapshotWithDefaults() {
        let dto = RoomSnapshotDTO(
            code: "ABC123",
            hostSocketId: nil,
            players: [PlayerDTO(socketId: "s1", nickname: "Bob", score: nil, isReady: nil)],
            maxTracksPerPlayer: nil,
            takenTracks: nil
        )
        let room = RoomMapper.map(dto)

        #expect(room.code == "ABC123")
        #expect(room.hostSocketId == "")            // nil → ""
        #expect(room.maxTracksPerPlayer == 3)       // nil → 3
        #expect(room.status == .lobby)              // défaut
        #expect(room.players.count == 1)
        #expect(room.players[0].score == 0)         // nil → 0
        #expect(room.players[0].isReady == false)   // nil → false
    }

    @Test("RoomSnapshot → Room conserve le status fourni")
    func mapsSnapshotWithExplicitStatus() {
        let dto = RoomSnapshotDTO(
            code: "X",
            hostSocketId: "h",
            players: [],
            maxTracksPerPlayer: 5,
            takenTracks: nil
        )
        let room = RoomMapper.map(dto, status: .playing)
        #expect(room.status == .playing)
        #expect(room.maxTracksPerPlayer == 5)
        #expect(room.hostSocketId == "h")
    }

    @Test("PlayerJoined → Player (score/ready par défaut)")
    func mapsPlayerJoined() {
        let player = RoomMapper.map(PlayerJoinedDTO(socketId: "s2", nickname: "Alice"))
        #expect(player.socketId == "s2")
        #expect(player.nickname == "Alice")
        #expect(player.score == 0)
        #expect(player.isReady == false)
    }

    // MARK: - Track (nullable)

    @Test("NormalizedTrack valide → Track avec provider mappé")
    func mapsValidTrack() throws {
        let dto = NormalizedTrackDTO(
            id: "t1", title: "One More Time", artist: "Daft Punk",
            albumCover: "https://cdn/x.jpg", previewUrl: "https://cdn/x.m4a",
            durationSec: 30, isrc: "ISRC1", provider: "SPOTIFY"
        )
        let track = try #require(RoomMapper.map(dto))
        #expect(track.id == "t1")
        #expect(track.provider == .spotify)
        #expect(track.previewURL.absoluteString == "https://cdn/x.m4a")
    }

    @Test("previewUrl vide → nil")
    func rejectsEmptyPreview() {
        let dto = NormalizedTrackDTO(
            id: "t1", title: "x", artist: "y",
            albumCover: "", previewUrl: "", durationSec: 30, isrc: nil, provider: "DEEZER"
        )
        #expect(RoomMapper.map(dto) == nil)
    }

    @Test("Provider inconnu → fallback deezer")
    func unknownProviderFallsBack() throws {
        let dto = NormalizedTrackDTO(
            id: "t1", title: "x", artist: "y",
            albumCover: "https://cdn/c.jpg", previewUrl: "https://cdn/p.m4a",
            durationSec: 30, isrc: nil, provider: "TIDAL"
        )
        let track = try #require(RoomMapper.map(dto))
        #expect(track.provider == .deezer)
    }

    // MARK: - Reveal

    @Test("Reveal → RoundReveal conserve votes/deltas/scores")
    func mapsReveal() {
        let dto = RevealDTO(
            trackId: "t1",
            ownerSocketId: "owner",
            votes: ["v1": "owner", "v2": "s3"],
            deltas: ["v1": 5, "owner": 0],
            scores: [PlayerScoreDTO(socketId: "owner", nickname: "Bob", score: 10)]
        )
        let reveal = RoomMapper.map(dto)
        #expect(reveal.ownerSocketId == "owner")
        #expect(reveal.votes["v1"] == "owner")
        #expect(reveal.deltas["v1"] == 5)
        #expect(reveal.scores.first?.nickname == "Bob")
    }

    // MARK: - Outbound (ingestion)

    @Test("TrackIngestionPayload → DTO aplati")
    func mapsIngestionPayload() {
        let payload = TrackIngestionPayload(
            providerTrackId: "applemusic:42",
            isrc: "ISRC9",
            title: "Digital Love",
            artist: "Daft Punk",
            albumCoverURL: URL(string: "https://cdn/cover.jpg"),
            previewURL: URL(string: "https://cdn/preview.m4a"),
            durationSec: 30,
            provider: .appleMusic
        )
        let dto = TrackIngestionMapper.map(payload, code: "ROOM42")

        #expect(dto.code == "ROOM42")
        #expect(dto.track.isrc == "ISRC9")
        #expect(dto.track.title == "Digital Love")
        #expect(dto.track.albumCover == "https://cdn/cover.jpg")
        #expect(dto.track.previewUrl == "https://cdn/preview.m4a")
        #expect(dto.track.provider == "APPLE_MUSIC")
        #expect(dto.track.durationSec == 30)
    }
}
