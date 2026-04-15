import SwiftUI
import UIKit
import Core
import DesignSystem

public struct LobbyView: View {
    @State private var viewModel: LobbyViewModel
    let coordinator: RoomCoordinator

    public init(action: LobbyAction, coordinator: RoomCoordinator) {
        self._viewModel = State(initialValue: LobbyViewModel(action: action))
        self.coordinator = coordinator
    }

    public var body: some View {
        ZStack {
            DSColors.background.ignoresSafeArea()
            DSNeonAmbience(intensity: 0.6)

            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(spacing: DSSpacing.xl) {
                        LobbyCodeSection(state: viewModel.state, roomCode: viewModel.roomCode)
                        if viewModel.state == .ready {
                            LobbyHostOptions(
                                isHost: viewModel.isHost,
                                maxTracksPerPlayer: viewModel.maxTracksPerPlayer,
                                onMaxTracksChange: { newValue in
                                    Task { await viewModel.setMaxTracks(newValue) }
                                }
                            )
                            LobbyPlayersGrid(players: viewModel.players)
                        }
                    }
                    .padding(.horizontal, DSSpacing.screenHorizontal)
                    .padding(.top, DSSpacing.l)
                    .padding(.bottom, 140)
                }
            }

            if viewModel.state == .ready {
                VStack {
                    Spacer()
                    bottomActions
                        .padding(.horizontal, DSSpacing.screenHorizontal)
                        .padding(.bottom, DSSpacing.xl)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear { viewModel.onAppear() }
        .alert("Erreur", isPresented: errorBinding) {
            Button("OK") { viewModel.clearError() }
        } message: {
            Text(viewModel.errorMessage ?? viewModel.initError ?? "")
        }
        // Transition Lobby → Prep : le serveur émit preparationStarted à tout
        // le monde quand le host tap "Commencer" → session.gameState = .preparing.
        .onChange(of: viewModel.session.gameState) { _, newState in
            if newState == .preparing {
                coordinator.showPrep(code: viewModel.roomCode, isHost: viewModel.isHost)
            } else if newState == .voting {
                // Fallback safety : si on manque la transition Prep pour une raison
                // quelconque, on peut aussi router vers Game depuis ici.
                coordinator.onStartGame?(viewModel.roomCode, viewModel.isHost)
            }
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil || viewModel.initError != nil },
            set: { if !$0 { viewModel.clearError() } }
        )
    }

    // MARK: - Inline sections

    private var header: some View {
        HStack {
            DSGlassIconButton(systemImage: "chevron.left") {
                Task {
                    await viewModel.leaveRoom()
                    coordinator.exitFeature()
                }
            }
            Spacer()
            DSEyebrow(viewModel.state == .ready ? "Lobby" : "Connexion…")
            Spacer()
            DSGlassIconButton(systemImage: "square.and.arrow.up") {
                guard !viewModel.roomCode.isEmpty else { return }
                UIPasteboard.general.string = viewModel.roomCode
            }
        }
        .padding(.horizontal, DSSpacing.screenHorizontal)
        .padding(.top, DSSpacing.s)
    }

    /// CTA host uniquement. Guest voit un état passif "En attente du host…".
    /// Si on revient du Prep (gameState == .preparing), on affiche "Reprendre
    /// la préparation" au lieu de "Commencer" — le player peut naviguer back
    /// pour référence puis retourner à la préparation.
    @ViewBuilder
    private var bottomActions: some View {
        if viewModel.isHost {
            DSPrimaryButton(
                viewModel.isPreparingPhase ? "Reprendre la préparation" : "Commencer",
                isLoading: viewModel.isStartingPreparation
            ) {
                if viewModel.isPreparingPhase {
                    coordinator.showPrep(code: viewModel.roomCode, isHost: true)
                } else {
                    Task { await viewModel.startPreparationTapped() }
                }
            }
            .disabled(viewModel.players.count < 2)
            .opacity(viewModel.players.count < 2 ? 0.5 : 1)
        } else if viewModel.isPreparingPhase {
            // Non-host qui remonte depuis Prep : peut y retourner.
            DSPrimaryButton("Reprendre la préparation") {
                coordinator.showPrep(code: viewModel.roomCode, isHost: false)
            }
        } else {
            Text("En attente du host…")
                .font(DSTypography.bodySmall)
                .foregroundStyle(DSColors.textMuted)
                .frame(maxWidth: .infinity)
                .padding(.vertical, DSSpacing.s)
        }
    }
}
