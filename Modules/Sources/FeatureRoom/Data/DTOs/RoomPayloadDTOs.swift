import Foundation

struct CreateRoomPayloadDTO: Encodable, Sendable {
    let nickname: String
}

struct JoinRoomPayloadDTO: Encodable, Sendable {
    let code: String
    let nickname: String
}

struct LeaveRoomPayloadDTO: Encodable, Sendable {
    init() {}
}

struct AddTrackPayloadDTO: Encodable, Sendable {
    let code: String
    let track: TrackIngestionDTO
}

struct TrackIngestionDTO: Encodable, Sendable {
    let providerTrackId: String?
    let isrc: String?
    let title: String
    let artist: String
    let albumCover: String?
    let previewUrl: String?
    let durationSec: Int?
    let provider: String
}

struct StartGamePayloadDTO: Encodable, Sendable {
    let code: String
}

struct VotePayloadDTO: Encodable, Sendable {
    let code: String
    let votedForSocketId: String
}

struct NextRoundPayloadDTO: Encodable, Sendable {
    let code: String
}

struct ReplayPayloadDTO: Encodable, Sendable {
    let code: String
}

// MARK: - Preparation

struct StartPreparationPayloadDTO: Encodable, Sendable {
    let code: String
}

struct SetMaxTracksPayloadDTO: Encodable, Sendable {
    let code: String
    let maxTracksPerPlayer: Int
}

struct RemoveTrackPayloadDTO: Encodable, Sendable {
    let code: String
    let trackId: String
}

struct SetReadyPayloadDTO: Encodable, Sendable {
    let code: String
    let isReady: Bool
}
