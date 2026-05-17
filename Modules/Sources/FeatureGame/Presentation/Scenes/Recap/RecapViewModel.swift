import Foundation
import Factory
import Core
import FeatureRoom

@MainActor
@Observable
public final class RecapViewModel {
    public let oldRoomCode: String
    public let isHost: Bool

    public private(set) var isRequestingReplay: Bool = false
    public private(set) var isLeaving: Bool = false
    public private(set) var errorMessage: String?

    @ObservationIgnored @Injected(\.roomRepository) private var repository

    public init(roomCode: String, isHost: Bool) {
        self.oldRoomCode = roomCode
        self.isHost = isHost
    }

    public var session: RoomSession { repository.session }
    public var finalScores: [PlayerScore] { session.finalScores ?? [] }
    public var localNickname: String? { session.localNickname }
    public var winner: PlayerScore? { finalScores.first }

    /// Vrai dès que la session pointe vers une nouvelle room (replayReady reçu)
    /// → la View bubble up vers AppCoordinator pour transitionner vers le Lobby.
    public var hasReplayReady: Bool {
        guard let currentCode = session.room?.code else { return false }
        return currentCode != oldRoomCode && session.gameState == .lobby
    }

    public var newReplayCode: String? {
        guard hasReplayReady else { return nil }
        return session.room?.code
    }

    // MARK: - Actions

    public func tapHome() async {
        guard !isLeaving else { return }
        isLeaving = true
        defer { isLeaving = false }
        do {
            try await repository.leaveRoom()
            // Côté serveur, leaveRoom + (si dernière personne) suppression.
            // La session sera reset à la prochaine création/join, ou par la navigation.
        } catch {
            errorMessage = "Impossible de quitter la room."
        }
    }

    public func tapReplay() async {
        guard !isRequestingReplay, !hasReplayReady else { return }
        isRequestingReplay = true
        defer { isRequestingReplay = false }
        do {
            try await repository.requestReplay(oldCode: oldRoomCode)
            // La transition vers Lobby est triggered par .onChange sur hasReplayReady côté View.
        } catch {
            errorMessage = "Impossible de relancer une partie."
        }
    }

    public func clearError() { errorMessage = nil }
}
