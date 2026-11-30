import Foundation
import Factory
import Core

public enum LobbyState: Equatable {
    case connecting
    case ready
    case failed(message: String)
}

@MainActor
@Observable
public final class LobbyViewModel {
    public let action: LobbyAction

    public private(set) var isStartingPreparation: Bool = false
    public private(set) var initError: String?

    @ObservationIgnored @Injected(\.roomRepository) private var repository
    @ObservationIgnored @Injected(\.createRoomUseCase) private var createRoom
    @ObservationIgnored @Injected(\.joinRoomUseCase) private var joinRoom

    // onAppear fires again when AddTrackView is popped; without this guard the lobby
    // would emit room:create / room:join a second time and strand the host in a new room.
    @ObservationIgnored private var hasPerformedInitialAction = false

    public init(action: LobbyAction) {
        self.action = action
    }

    // MARK: - Session

    public var session: RoomSession { repository.session }

    public var roomCode: String {
        session.room?.code ?? fallbackCode
    }

    public var players: [Player] {
        session.room?.players ?? []
    }

    public var trackCount: Int { session.trackCount }

    public var state: LobbyState {
        if let err = initError ?? session.lastError {
            return .failed(message: err)
        }
        return session.room == nil ? .connecting : .ready
    }

    public var isHost: Bool {
        guard let room = session.room, let nick = session.localNickname else { return false }
        if case .create = action { return true }
        return room.players.first?.nickname == nick
    }

    public var errorMessage: String? { session.lastError }

    // MARK: - Actions

    public func onAppear() {
        guard !hasPerformedInitialAction else { return }
        hasPerformedInitialAction = true
        Task { await performInitialAction() }
    }

    public func startPreparationTapped() async {
        guard isHost, !roomCode.isEmpty, !isStartingPreparation else { return }
        isStartingPreparation = true
        defer { isStartingPreparation = false }
        do {
            try await repository.startPreparation(code: roomCode)
        } catch {
            initError = (error as? AppError)?.userMessage ?? "Impossible de démarrer la préparation."
        }
    }

    public func setMaxTracks(_ max: Int) async {
        guard isHost, !roomCode.isEmpty else { return }
        do {
            try await repository.setMaxTracks(code: roomCode, max: max)
        } catch {
            initError = (error as? AppError)?.userMessage ?? "Impossible de modifier ce réglage."
        }
    }

    public var isPreparingPhase: Bool {
        session.gameState == .preparing
    }

    public var maxTracksPerPlayer: Int { session.maxTracksPerPlayer }

    public func clearError() {
        initError = nil
        repository.session.lastError = nil
    }

    public func leaveRoom() async {
        try? await repository.leaveRoom()
    }

    // MARK: - Private

    private var fallbackCode: String {
        if case .join(let code, _) = action { return code }
        return ""
    }

    private func performInitialAction() async {
        do {
            switch action {
            case .create(let nickname):
                try await createRoom.execute(nickname: nickname)
            case .join(let code, let nickname):
                try await joinRoom.execute(input: JoinRoomInput(code: code, nickname: nickname))
            case .replay:
                await repository.connect()
            }
        } catch {
            Log.room.error("Initial action failed: \(error.localizedDescription)")
            initError = (error as? AppError)?.userMessage ?? "Connexion impossible."
        }
    }
}
