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
        } catch {
            errorMessage = "Impossible de relancer une partie."
        }
    }

    public func clearError() { errorMessage = nil }
}
