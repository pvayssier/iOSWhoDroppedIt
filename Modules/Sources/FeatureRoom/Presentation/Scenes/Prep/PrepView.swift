import SwiftUI
import Core
import DesignSystem

/// Écran de préparation — chaque joueur ajoute ses tracks + marque "prêt".
/// Le host lance la partie quand tout le monde est prêt.
///
/// Search est présenté en `.sheet` modal (pas de navigation push).
public struct PrepView: View {
    @State private var viewModel: PrepViewModel
    @State private var showsSearch: Bool = false
    let coordinator: RoomCoordinator

    public init(roomCode: String, isHost: Bool, coordinator: RoomCoordinator) {
        self._viewModel = State(initialValue: PrepViewModel(roomCode: roomCode, isHost: isHost))
        self.coordinator = coordinator
    }

    public var body: some View {
        ZStack {
            DSColors.background.ignoresSafeArea()
            DSNeonAmbience(intensity: 0.6)

            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(alignment: .leading, spacing: DSSpacing.xl) {
                        titleSection
                        PrepMyTracksSection(
                            slots: viewModel.slots,
                            filledCount: viewModel.myTracksCount,
                            maxTracks: viewModel.maxTracksPerPlayer,
                            onRemove: { trackId in
                                Task { await viewModel.removeTrack(trackId) }
                            },
                            onAdd: { showsSearch = true }
                        )
                        PrepReadyStrip(
                            players: viewModel.players,
                            readyCount: viewModel.readyPlayersCount,
                            totalCount: viewModel.totalPlayers
                        )
                    }
                    .padding(.horizontal, DSSpacing.screenHorizontal)
                    .padding(.top, DSSpacing.l)
                    .padding(.bottom, 120)
                }
            }

            VStack {
                Spacer()
                PrepBottomCTA(
                    isHost: viewModel.isHost,
                    isLocalReady: viewModel.isLocalReady,
                    canReady: viewModel.canReady,
                    allNonHostReady: viewModel.allNonHostReady,
                    readyCount: viewModel.readyPlayersCount,
                    totalCount: viewModel.totalPlayers,
                    isBusy: viewModel.isTogglingReady || viewModel.isStartingGame,
                    onReadyTap: {
                        Task { await viewModel.toggleReady() }
                    },
                    onStartTap: {
                        Task { await viewModel.startGameTapped() }
                    }
                )
                .padding(.horizontal, DSSpacing.screenHorizontal)
                .padding(.bottom, DSSpacing.xl)
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showsSearch) {
            NavigationStack {
                AddTrackView(roomCode: viewModel.roomCode, onConfirmed: {
                    showsSearch = false
                })
            }
            .presentationDetents([.large])
        }
        // Transition Prep → Game observée via gameState — le serveur émit
        // gameStarted + trackPlaying quand le host tap "Lancer".
        .onChange(of: viewModel.session.gameState) { _, newState in
            if newState == .voting {
                coordinator.onStartGame?(viewModel.roomCode, viewModel.isHost)
            }
        }
        .alert("Erreur", isPresented: errorBinding) {
            Button("OK") { viewModel.clearError() }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.clearError() } }
        )
    }

    // MARK: - Sections

    private var header: some View {
        HStack {
            DSGlassIconButton(systemImage: "chevron.left") {
                // Retour visuel au Lobby (le player reste dans la room côté serveur).
                coordinator.goBack()
            }
            Spacer()
            DSEyebrow("Préparation")
            Spacer()
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, DSSpacing.screenHorizontal)
        .padding(.top, DSSpacing.s)
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xxs) {
            Text("Ajoute tes musiques")
                .font(DSTypography.display(24, weight: .bold))
                .foregroundStyle(DSColors.text)
                .tracking(-0.3)
            Text("Les autres ne verront jamais ta liste avant le round.")
                .font(DSTypography.bodySmall)
                .foregroundStyle(DSColors.textMuted)
        }
    }
}
