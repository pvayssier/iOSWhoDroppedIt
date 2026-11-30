import SwiftUI
import Core
import FeatureRoom

nonisolated enum AppScreen: Hashable {
    case home
    case room(action: LobbyAction)
    case game(roomCode: String, isHost: Bool)
    case recap(roomCode: String, isHost: Bool)
}

@MainActor
@Observable
final class AppCoordinator: Coordinator {
    typealias Route = AppScreen

    var currentScreen: AppScreen = .home

    init() {}

    func startCreateRoom(nickname: String) {
        currentScreen = .room(action: .create(nickname: nickname))
    }

    func startJoinRoom(code: String, nickname: String) {
        currentScreen = .room(action: .join(code: code, nickname: nickname))
    }

    func startReplayLobby() {
        currentScreen = .room(action: .replay)
    }

    func goToGame(roomCode: String, isHost: Bool) {
        currentScreen = .game(roomCode: roomCode, isHost: isHost)
    }

    func goToRecap(roomCode: String, isHost: Bool) {
        currentScreen = .recap(roomCode: roomCode, isHost: isHost)
    }

    func goHome() {
        currentScreen = .home
    }
}
