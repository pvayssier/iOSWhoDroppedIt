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

    /// Titre du round qu'on vient de jouer — porte la pochette affichée sur la
    /// carte du dropper. Reçu via `room:trackPlaying` et conservé pendant tout
    /// le reveal (seul `gameEnded` le remet à nil).
    public var track: PlayingTrackInfo? { session.currentTrack }

    /// Le dropper révélé (Player complet depuis la room).
    public var dropper: Player? {
        guard let id = reveal?.ownerSocketId else { return nil }
        return session.room?.players.first { $0.socketId == id }
    }

    /// Le joueur LOCAL a-t-il bien voté ?
    public var localGuessedCorrectly: Bool? {
        guard let me = session.room?.players.first(where: { $0.nickname == localNickname }),
              let myVote = reveal?.votes[me.socketId] else {
            return nil // dropper ou n'a pas voté
        }
        return myVote == reveal?.ownerSocketId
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
