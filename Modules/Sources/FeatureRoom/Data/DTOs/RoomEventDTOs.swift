import Foundation

struct RoomSnapshotDTO: Decodable, Sendable {
    let code: String
    let hostSocketId: String?
    let players: [PlayerDTO]
    let maxTracksPerPlayer: Int?
    let takenTracks: [TakenTrackDTO]?
}

struct TakenTrackDTO: Decodable, Sendable {
    let trackId: String
    let providerTrackId: String?
    let isrc: String?
}

struct PlayerDTO: Decodable, Sendable {
    let socketId: String
    let nickname: String
    let score: Int?
    let isReady: Bool?
}

struct PlayerJoinedDTO: Decodable, Sendable {
    let socketId: String
    let nickname: String
}

struct PlayerLeftDTO: Decodable, Sendable {
    let socketId: String
    let nickname: String
}

struct TrackAddedDTO: Decodable, Sendable {
    let trackId: String
    let takenTracks: [TakenTrackDTO]?
}

struct GameStartedDTO: Decodable, Sendable {
    let code: String
    let players: [PlayerDTO]
}

struct TrackPlayingDTO: Decodable, Sendable {
    let trackId: String
    let previewUrl: String
    let title: String
    let artist: String
    let albumCover: String?
    let isYours: Bool?
    let expectedVotes: Int?
}

struct VoteUpdateDTO: Decodable, Sendable {
    let totalVotes: Int
    let expectedVotes: Int
}

struct RevealDTO: Decodable, Sendable {
    let trackId: String
    let ownerSocketId: String
    let votes: [String: String]
    let deltas: [String: Int]
    let scores: [PlayerScoreDTO]
}

struct PlayerScoreDTO: Decodable, Sendable {
    let socketId: String
    let nickname: String
    let score: Int
}

struct GameEndedDTO: Decodable, Sendable {
    let finalScores: [PlayerScoreDTO]
}

struct RoomErrorDTO: Decodable, Sendable {
    let on: String?
    let reason: String
}

// MARK: - Preparation

struct PreparationStartedDTO: Decodable, Sendable {
    let code: String
    let maxTracksPerPlayer: Int
    let players: [PlayerDTO]
    let takenTracks: [TakenTrackDTO]?
}

struct MaxTracksUpdatedDTO: Decodable, Sendable {
    let maxTracksPerPlayer: Int
}

struct TrackRemovedDTO: Decodable, Sendable {
    let trackId: String
    let takenTracks: [TakenTrackDTO]?
}

struct MyTracksDTO: Decodable, Sendable {
    let tracks: [NormalizedTrackDTO]
}

struct PlayerReadyChangedDTO: Decodable, Sendable {
    let socketId: String
    let isReady: Bool
}
