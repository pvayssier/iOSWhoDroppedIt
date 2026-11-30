import Foundation

public struct Room: Sendable, Equatable, Identifiable {
    public let code: String
    public let hostSocketId: String
    public let players: [Player]
    public let status: RoomStatus
    public let maxTracksPerPlayer: Int

    public var id: String { code }

    public init(
        code: String,
        hostSocketId: String,
        players: [Player],
        status: RoomStatus,
        maxTracksPerPlayer: Int = 3
    ) {
        self.code = code
        self.hostSocketId = hostSocketId
        self.players = players
        self.status = status
        self.maxTracksPerPlayer = maxTracksPerPlayer
    }

    public func updating(
        players: [Player]? = nil,
        status: RoomStatus? = nil,
        maxTracksPerPlayer: Int? = nil
    ) -> Room {
        Room(
            code: code,
            hostSocketId: hostSocketId,
            players: players ?? self.players,
            status: status ?? self.status,
            maxTracksPerPlayer: maxTracksPerPlayer ?? self.maxTracksPerPlayer
        )
    }
}

public enum RoomStatus: String, Sendable, Equatable {
    case lobby
    case preparing
    case playing
    case ended
}
