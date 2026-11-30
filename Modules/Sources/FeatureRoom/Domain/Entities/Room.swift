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
}

public enum RoomStatus: String, Sendable, Equatable {
    case lobby
    case preparing
    case playing
    case ended
}

public struct Player: Sendable, Equatable, Identifiable {
    public let socketId: String
    public let nickname: String
    public let score: Int
    public let isReady: Bool

    public var id: String { socketId }

    public init(
        socketId: String,
        nickname: String,
        score: Int = 0,
        isReady: Bool = false
    ) {
        self.socketId = socketId
        self.nickname = nickname
        self.score = score
        self.isReady = isReady
    }

    public func settingReady(_ isReady: Bool) -> Player {
        Player(socketId: socketId, nickname: nickname, score: score, isReady: isReady)
    }
}
