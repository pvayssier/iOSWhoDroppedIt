import SwiftUI
import Factory
import Core
import FeatureRoom

public struct GameFeatureView: View {
    @State private var coordinator = GameCoordinator()
    private let roomCode: String
    private let isHost: Bool
    private let onGameEnded: (_ roomCode: String, _ isHost: Bool) -> Void

    @ObservationIgnored @Injected(\.roomRepository) private var repository

    public init(
        roomCode: String,
        isHost: Bool = true,
        onExit: (() -> Void)? = nil,
        onGameEnded: @escaping (_ roomCode: String, _ isHost: Bool) -> Void
    ) {
        self.roomCode = roomCode
        self.isHost = isHost
        self.onGameEnded = onGameEnded
        coordinator.onExit = onExit
    }

    public var body: some View {
        NavigationStack(path: $coordinator.path) {
            GameView(
                roomCode: roomCode,
                isHost: isHost,
                onReveal: { coordinator.showReveal() },
                onQuit: { coordinator.onExit?() }
            )
            .navigationDestination(for: GameRoute.self) { _ in
                RevealView(roomCode: roomCode, isHost: isHost)
            }
        }
        .onChange(of: repository.session.gameState) { _, newState in
            switch newState {
            case .voting:
                coordinator.popToGame()
            case .ended:
                onGameEnded(roomCode, isHost)
            default:
                break
            }
        }
    }
}
