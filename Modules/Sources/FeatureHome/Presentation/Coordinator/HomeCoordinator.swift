import SwiftUI
import Core

public enum HomeRoute: Hashable {
    case joinRoom
}

@MainActor
@Observable
public final class HomeCoordinator: Coordinator {
    public typealias Route = HomeRoute

    public var path = NavigationPath()

    /// Bubble up vers AppCoordinator pour les transitions de feature.
    public var onCreateRoom: ((_ nickname: String) -> Void)?
    public var onJoinRoom: ((_ code: String, _ nickname: String) -> Void)?

    public init() {}

    public func showJoinRoom() {
        path.append(HomeRoute.joinRoom)
    }

    public func goBack() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }
}
