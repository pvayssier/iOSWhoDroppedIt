import Foundation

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
