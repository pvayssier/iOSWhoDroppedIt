import SwiftUI
import Core

public enum RoomRoute: Hashable {
    case lobby(action: LobbyAction)
    case prep(code: String, isHost: Bool)
}

@MainActor
@Observable
public final class RoomCoordinator: Coordinator {
    public typealias Route = RoomRoute

    public var path = NavigationPath()

    public var onExit: (() -> Void)?
    public var onStartGame: ((_ roomCode: String, _ isHost: Bool) -> Void)?

    public init() {}

    public func showPrep(code: String, isHost: Bool) {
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
