import Foundation

/// Snapshot du résultat d'un round, broadcast par le serveur.
/// Le client le stocke dans RoomSession.currentReveal pour driver l'écran Reveal.
public struct RoundReveal: Equatable, Sendable {
    public let trackId: String
    public let ownerSocketId: String
    /// voterSocketId → votedForSocketId
    public let votes: [String: String]
    /// socketId → delta de score sur ce round
    public let deltas: [String: Int]
    /// scoreboard trié desc — source de vérité pour le classement
    public let scores: [PlayerScore]

    public init(
        trackId: String,
        ownerSocketId: String,
        votes: [String: String],
        deltas: [String: Int],
        scores: [PlayerScore]
    ) {
        self.trackId = trackId
        self.ownerSocketId = ownerSocketId
        self.votes = votes
        self.deltas = deltas
        self.scores = scores
    }
}

public struct PlayerScore: Equatable, Sendable, Identifiable {
    public let socketId: String
    public let nickname: String
    public let score: Int

    public var id: String { socketId }

    public init(socketId: String, nickname: String, score: Int) {
        self.socketId = socketId
        self.nickname = nickname
        self.score = score
    }
}
