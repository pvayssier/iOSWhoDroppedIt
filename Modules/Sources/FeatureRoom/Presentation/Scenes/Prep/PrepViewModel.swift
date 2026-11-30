import Foundation
import Factory
import Core

public enum PrepSlot: Equatable, Identifiable {
    case filled(Track)
    case empty(index: Int)

    public var id: String {
        switch self {
        case .filled(let track): return "filled:\(track.id)"
        case .empty(let idx): return "empty:\(idx)"
        }
    }
}

@MainActor
@Observable
public final class PrepViewModel {
    public let roomCode: String
    public let isHost: Bool

    public private(set) var isTogglingReady: Bool = false
    public private(set) var isStartingGame: Bool = false

    @ObservationIgnored @Injected(\.roomRepository) private var repository

    public init(roomCode: String, isHost: Bool) {
        self.roomCode = roomCode
        self.isHost = isHost
    }

    // MARK: - Derived from session

    public var session: RoomSession { repository.session }

    public var maxTracksPerPlayer: Int { session.maxTracksPerPlayer }

    public var slots: [PrepSlot] {
        var result: [PrepSlot] = session.myTracks.map { .filled($0) }
        let missing = max(0, maxTracksPerPlayer - result.count)
        for i in 0..<missing {
            result.append(.empty(index: session.myTracks.count + i))
        }
        return result
    }

    public var myTracksCount: Int { session.myTracks.count }
    public var canReady: Bool { myTracksCount >= maxTracksPerPlayer }

    public var players: [Player] { session.room?.players ?? [] }
    public var totalPlayers: Int { players.count }
    public var readyPlayersCount: Int { players.filter { $0.isReady }.count }

    public var allNonHostReady: Bool {
        let nonHosts = players.filter { $0.socketId != session.room?.hostSocketId }
        guard !nonHosts.isEmpty else { return false }
        return nonHosts.allSatisfy { $0.isReady }
    }

    public var isLocalReady: Bool {
        guard let nickname = session.localNickname else { return false }
        return players.first { $0.nickname == nickname }?.isReady ?? false
    }

    public var errorMessage: String? { session.lastError }

    // MARK: - Actions

    public func toggleReady() async {
        guard !isHost, canReady, !isTogglingReady else { return }
        isTogglingReady = true
        defer { isTogglingReady = false }
        do {
            try await repository.setReady(code: roomCode, isReady: !isLocalReady)
        } catch {
        }
    }

    public func removeTrack(_ trackId: String) async {
        do {
            try await repository.removeTrack(code: roomCode, trackId: trackId)
        } catch {
        }
    }

    public func startGameTapped() async {
        guard isHost, allNonHostReady, !isStartingGame else { return }
        isStartingGame = true
        defer { isStartingGame = false }
        do {
            try await repository.startGame(code: roomCode)
        } catch {
        }
    }

    public func clearError() { session.lastError = nil }
}
