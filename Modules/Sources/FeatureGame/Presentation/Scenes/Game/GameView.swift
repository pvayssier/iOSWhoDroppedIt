import SwiftUI
import Core
import DesignSystem

public struct GameView: View {
    @State private var viewModel: GameViewModel
    @State private var showsQuitConfirmation = false
    let onReveal: () -> Void
    let onQuit: () -> Void

    public init(
        roomCode: String,
        isHost: Bool,
        onReveal: @escaping () -> Void,
        onQuit: @escaping () -> Void = {}
    ) {
        self._viewModel = State(initialValue: GameViewModel(
            roomCode: roomCode,
            isHost: isHost
        ))
        self.onReveal = onReveal
        self.onQuit = onQuit
    }

    public var body: some View {
        ZStack {
            DSColors.background.ignoresSafeArea()
            DSNeonAmbience(intensity: 0.7)

            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(spacing: DSSpacing.xl) {
                        GameTimer(remainingSec: viewModel.remainingSec, totalSec: 30)
                        gridOrDropperPanel
                        voteHintIfApplicable
                    }
                    .padding(.horizontal, DSSpacing.screenHorizontal)
                    .padding(.top, DSSpacing.l)
                    .padding(.bottom, 160)
                }
            }

            VStack {
                Spacer()
                if let track = viewModel.track {
                    GameNowPlayingBanner(
                        track: track,
                        elapsedSec: viewModel.elapsedSec,
                        isPlaying: viewModel.isPlaying,
                        isHost: viewModel.isHost,
                        onTogglePlay: { viewModel.togglePlay() }
                    )
                    .padding(.horizontal, DSSpacing.m)
                    .padding(.bottom, DSSpacing.xl)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear { viewModel.onAppear() }
        .onDisappear { viewModel.onDisappear() }
        .onChange(of: viewModel.track) { _, _ in
            viewModel.onTrackChanged()
        }
        .onChange(of: viewModel.session.gameState) { _, newState in
            if newState == .revealing {
                onReveal()
            }
        }
    }

    // MARK: - Sections

    private var header: some View {
        HStack {
            DSGlassIconButton(systemImage: "xmark") { showsQuitConfirmation = true }
                .confirmationDialog(
                    "Quitter la partie ?",
                    isPresented: $showsQuitConfirmation,
                    titleVisibility: .visible
                ) {
                    Button("Quitter", role: .destructive) {
                        Task {
                            await viewModel.leaveRoom()
                            onQuit()
                        }
                    }
                    Button("Annuler", role: .cancel) {}
                }
            Spacer()
            DSEyebrow(viewModel.isDropper ? "Tu es le dropper" : "Vote en cours")
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: "person.2.fill")
                    .font(.system(size: 11, weight: .semibold))
                Text("\(viewModel.voteCount) / \(viewModel.expectedVotes)")
                    .font(DSTypography.displayBody)
            }
            .foregroundStyle(DSColors.text)
            .padding(.horizontal, DSSpacing.s)
            .frame(height: 44)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().stroke(DSColors.stroke, lineWidth: 1))
        }
        .padding(.horizontal, DSSpacing.screenHorizontal)
        .padding(.top, DSSpacing.s)
    }

    @ViewBuilder
    private var gridOrDropperPanel: some View {
        if viewModel.isDropper {
            GameDropperPanel(
                voteCount: viewModel.voteCount,
                expectedVotes: viewModel.expectedVotes
            )
        } else {
            GamePlayerGrid(
                players: viewModel.session.room?.players ?? [],
                localNickname: viewModel.session.localNickname,
                votedSocketId: viewModel.votedPlayerId,
                disabled: viewModel.remainingSec == 0
            ) { socketId in
                viewModel.vote(for: socketId)
            }
        }
    }

    @ViewBuilder
    private var voteHintIfApplicable: some View {
        if !viewModel.isDropper {
            GameVoteHint(votedPlayerName: votedPlayerName)
        }
    }

    private var votedPlayerName: String? {
        guard let id = viewModel.votedPlayerId else { return nil }
        return viewModel.session.room?.players.first { $0.socketId == id }?.nickname
    }
}
