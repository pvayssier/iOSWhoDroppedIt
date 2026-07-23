import SwiftUI
import Core

/// Routes internes à la feature Room.
public enum RoomRoute: Hashable {
    case lobby(action: LobbyAction)
    /// Écran de préparation (ajout tracks + ready). Suit le Lobby.
    case prep(code: String, isHost: Bool)
}

@MainActor
@Observable
public final class RoomCoordinator: Coordinator {
    public typealias Route = RoomRoute

    public var path = NavigationPath()

    public var onExit: (() -> Void)?
    /// Bubble up vers AppCoordinator avec l'info host. La track elle-même
    /// vit dans RoomSession (singleton) — pas besoin de la transporter.
    public var onStartGame: ((_ roomCode: String, _ isHost: Bool) -> Void)?

    public init() {}

    public func showPrep(code: String, isHost: Bool) {
        // Évite les doublons si l'event preparationStarted arrive plusieurs fois.
        guard path.isEmpty else { return }
        path.append(RoomRoute.prep(code: code, isHost: isHost))
    }

    public func goBack() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    public func exitFeature() {
        path = NavigationPath()
        onExit?()
    }
}
