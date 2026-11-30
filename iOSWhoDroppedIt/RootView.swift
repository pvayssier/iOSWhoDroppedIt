//
//  RootView.swift
//  iOSWhoDroppedIt
//

import SwiftUI
import DesignSystem
import FeatureHome
import FeatureRoom
import FeatureGame

struct RootView: View {
    @Bindable var coordinator: AppCoordinator

    /// Override du thème système choisi par l'utilisateur (Système/Clair/Sombre).
    @AppStorage(AppTheme.storageKey) private var theme: AppTheme = .system

    /// Splash animée affichée par-dessus le contenu au lancement.
    @State private var isBooting = true

    /// L'app n'a rien à charger au démarrage (pas d'auth, le socket ne se
    /// connecte qu'à la création/jonction d'une room). Cette durée est donc
    /// purement perceptive : assez longue pour voir l'animation, randomisée
    /// pour que le lancement ne paraisse pas mécaniquement identique.
    private static let splashDuration: ClosedRange<Double> = 0.8...1.2

    var body: some View {
        Group {
            switch coordinator.currentScreen {
            case .home:
                HomeFeatureView(
                    onCreateRoom: { nickname in
                        coordinator.startCreateRoom(nickname: nickname)
                    },
                    onJoinRoom: { code, nickname in
                        coordinator.startJoinRoom(code: code, nickname: nickname)
                    }
                )

            case .room(let action):
                RoomFeatureView(
                    initialAction: action,
                    onExit: { coordinator.goHome() },
                    onStartGame: { roomCode, isHost in
                        coordinator.goToGame(roomCode: roomCode, isHost: isHost)
                    }
                )

            case .game(let roomCode, let isHost):
                GameFeatureView(
                    roomCode: roomCode,
                    isHost: isHost,
                    onExit: { coordinator.goHome() },
                    onGameEnded: { code, isHost in
                        coordinator.goToRecap(roomCode: code, isHost: isHost)
                    }
                )

            case .recap(let roomCode, let isHost):
                RecapView(
                    roomCode: roomCode,
                    isHost: isHost,
                    onGoHome: { coordinator.goHome() },
                    // Quand le serveur a ack le replay, la session pointe sur
                    // la nouvelle room — on route vers le Lobby en mode .replay
                    // qui ne re-emit pas create/join.
                    onReplayReady: { _ in coordinator.startReplayLobby() }
                )
            }
        }
        .animation(.easeInOut, value: coordinator.currentScreen)
        .overlay {
            if isBooting {
                DSSplash()
                    .transition(.opacity)
            }
        }
        .task {
            try? await Task.sleep(for: .seconds(Double.random(in: Self.splashDuration)))
            withAnimation(.easeOut(duration: 0.35)) { isBooting = false }
        }
        .preferredColorScheme(theme.colorScheme)
    }
}
