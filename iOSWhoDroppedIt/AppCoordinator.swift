//
//  AppCoordinator.swift
//  iOSWhoDroppedIt
//
//  Coordinator racine — pilote les transitions ENTRE features.
//

import SwiftUI
import Core
import FeatureRoom

nonisolated enum AppScreen: Hashable {
    case home
    case room(action: LobbyAction)
    /// La track elle-même vit dans RoomSession (singleton) — pas besoin de la
    /// transporter via la route. On garde seulement les infos nécessaires
    /// au routing : roomCode + isHost.
    case game(roomCode: String, isHost: Bool)
    /// Recap de fin de partie — affiche le classement final + CTA Accueil/Rejouer.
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
        // Pas de nickname/code à transporter : la session est déjà set par
        // le handler room:replayReady. LobbyAction.replay est un no-op qui
        // rend juste le Lobby sur la session existante.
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
