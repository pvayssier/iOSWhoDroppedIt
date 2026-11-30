import SwiftUI
import Core

public enum GameRoute: Hashable {
    case reveal
}

@MainActor
@Observable
public final class GameCoordinator: Coordinator {
    public typealias Route = GameRoute

    public var path = NavigationPath()
    public var onExit: (() -> Void)?

    public init() {}

    public func showReveal() {
        guard path.isEmpty else { return }
        path.append(GameRoute.reveal)
    }

    public func popToGame() {
        path = NavigationPath()
    }
}
