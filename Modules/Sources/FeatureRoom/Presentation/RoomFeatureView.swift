import SwiftUI
import Core

/// Surface publique de la feature Room.
public struct RoomFeatureView: View {
    @State private var coordinator: RoomCoordinator
    private let initialAction: LobbyAction

    public init(
        initialAction: LobbyAction,
        onExit: (() -> Void)? = nil,
        onStartGame: ((String, Bool) -> Void)? = nil
    ) {
        let coord = RoomCoordinator()
        coord.onExit = onExit
        coord.onStartGame = onStartGame
        self._coordinator = State(initialValue: coord)
        self.initialAction = initialAction
    }

    public var body: some View {
        NavigationStack(path: $coordinator.path) {
            LobbyView(action: initialAction, coordinator: coordinator)
                .navigationDestination(for: RoomRoute.self) { route in
                    destination(for: route)
                }
        }
    }

    @ViewBuilder
    private func destination(for route: RoomRoute) -> some View {
        switch route {
        case .lobby(let action):
            LobbyView(action: action, coordinator: coordinator)
        case .prep(let code, let isHost):
            PrepView(roomCode: code, isHost: isHost, coordinator: coordinator)
        }
    }
}
