import Foundation
import Factory
import Core
import FeatureRoom

@MainActor
@Observable
public final class RevealViewModel {
    public let roomCode: String
    public let isHost: Bool

    public private(set) var isAdvancing: Bool = false
    public private(set) var errorMessage: String?

    @ObservationIgnored @Injected(\.roomRepository) private var repository

    public init(roomCode: String, isHost: Bool) {
        self.roomCode = roomCode
        self.isHost = isHost
    }

    public var session: RoomSession { repository.session }
    public var reveal: RoundReveal? { session.currentReveal }
    public var localNickname: String? { session.localNickname }

    public var track: PlayingTrackInfo? { session.currentTrack }

    public var dropper: Player? {
        guard let id = reveal?.ownerSocketId else { return nil }
        return session.room?.players.first { $0.socketId == id }
    }

    public var localGuessedCorrectly: Bool? {
        guard let me = session.room?.players.first(where: { $0.nickname == localNickname }),
              let myVote = reveal?.votes[me.socketId] else {
            return nil
        }
        return myVote == reveal?.ownerSocketId
    }

    public var revealedPlayers: [RevealedPlayer] {
        guard let players = session.room?.players, let reveal else { return [] }
        let localPlayer = players.first { $0.nickname == localNickname }
        let myVote = localPlayer.flatMap { reveal.votes[$0.socketId] }

        return players.enumerated().map { index, player in
            let isDropper = player.socketId == reveal.ownerSocketId
            return RevealedPlayer(
                player: player,
                index: index,
                isDropper: isDropper,
                wasWronglyAccused: !isDropper && myVote == player.socketId
            )
        }
    }

    public var scoreboardEntries: [ScoreboardEntry] {
        let deltas = reveal?.deltas ?? [:]
        return (reveal?.scores ?? []).enumerated().map { index, score in
            ScoreboardEntry(
                rank: index + 1,
                socketId: score.socketId,
                name: score.nickname,
                score: score.score,
                delta: deltas[score.socketId] ?? 0,
                isYou: score.nickname == localNickname
            )
        }
    }

    public func pointsDelta(for player: Player) -> Int {
        reveal?.deltas[player.socketId] ?? 0
    }

    public func goNextRound() async {
        guard isHost, !isAdvancing else { return }
        isAdvancing = true
        defer { isAdvancing = false }
        do {
            try await repository.nextRound(code: roomCode)
        } catch {
            errorMessage = "Impossible de lancer le round suivant."
        }
    }

    public func clearError() { errorMessage = nil }
}
