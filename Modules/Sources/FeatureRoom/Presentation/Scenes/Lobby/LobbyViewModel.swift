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

    /// Garde-fou : `.onAppear` peut se déclencher plusieurs fois (notamment au
    /// pop de AddTrackView), or `performInitialAction` émet `room:create` /
    /// `room:join`. Sans ce flag, chaque retour au Lobby crée une NOUVELLE
    /// room côté serveur, isolant le host. → bug "host seul dans 5GPWWV".
    @ObservationIgnored private var hasPerformedInitialAction = false

    public init(action: LobbyAction) {
        self.action = action
    }

    // MARK: - Lecture session (re-rendu auto via Observation)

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

    /// Bascule LOBBY → PREPARING pour tout le monde (host only).
    /// Le serveur broadcast preparationStarted qui déclenche la transition
    /// vers PrepView côté chaque client via observation de gameState.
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

    /// Change la limite de tracks par joueur (host only, LOBBY phase).
    public func setMaxTracks(_ max: Int) async {
        guard isHost, !roomCode.isEmpty else { return }
        do {
            try await repository.setMaxTracks(code: roomCode, max: max)
        } catch {
            initError = (error as? AppError)?.userMessage ?? "Impossible de modifier ce réglage."
        }
    }

    /// True si la Room est déjà en phase preparing (retour visuel depuis Prep).
    /// La LobbyView affiche alors "Reprendre la préparation" au lieu de "Commencer".
    public var isPreparingPhase: Bool {
        session.gameState == .preparing
    }

    public var maxTracksPerPlayer: Int { session.maxTracksPerPlayer }

    public func clearError() {
        initError = nil
        repository.session.lastError = nil
    }

    /// Quitte explicitement la room côté serveur (back button).
    /// Best-effort : si le WS échoue, on dégage quand même côté client pour
    /// pas bloquer la navigation. Le serveur cleanupera au pire au disconnect.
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
            await repository.connect()
            switch action {
            case .create(let nickname):
                try await repository.createRoom(nickname: nickname)
            case .join(let code, let nickname):
                try await repository.joinRoom(code: code, nickname: nickname)
            case .replay:
                // Pas d'emit : la session a déjà été pré-remplie par
                // room:replayReady au moment où le user a tap "Rejouer" sur Recap.
                break
            }
        } catch {
            Log.room.error("Initial action failed: \(error.localizedDescription)")
            initError = (error as? AppError)?.userMessage ?? "Connexion impossible."
        }
    }
}
