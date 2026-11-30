import SwiftUI
import Core
import DesignSystem
import FeatureRoom

public struct RecapView: View {
    @State private var viewModel: RecapViewModel
    let onGoHome: () -> Void
    let onReplayReady: (_ newRoomCode: String) -> Void

    public init(
        roomCode: String,
        isHost: Bool,
        onGoHome: @escaping () -> Void,
        onReplayReady: @escaping (_ newRoomCode: String) -> Void
    ) {
        self._viewModel = State(initialValue: RecapViewModel(roomCode: roomCode, isHost: isHost))
        self.onGoHome = onGoHome
        self.onReplayReady = onReplayReady
    }

    public var body: some View {
        ZStack {
            DSColors.background.ignoresSafeArea()
            DSNeonAmbience(intensity: 1.1)

            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(spacing: DSSpacing.l) {
                        if viewModel.finalScores.count >= 3 {
                            RecapPodium(
                                topThree: Array(viewModel.finalScores.prefix(3)),
                                localNickname: viewModel.localNickname
                            )
                        }
                        RecapStandings(
                            entries: viewModel.finalScores,
                            startRank: 1,
                            localNickname: viewModel.localNickname,
                            title: "Classement complet"
                        )
                    }
                    .padding(.horizontal, DSSpacing.m)
                    .padding(.top, DSSpacing.xl)
                    .padding(.bottom, DSSpacing.m)
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            bottomActions
                .padding(.horizontal, DSSpacing.m)
                .padding(.top, DSSpacing.s)
                .padding(.bottom, DSSpacing.s)
                .background(DSColors.background.opacity(0.0))
        }
        .navigationBarHidden(true)
        .onChange(of: viewModel.hasReplayReady) { _, ready in
            guard ready, let code = viewModel.newReplayCode else { return }
            onReplayReady(code)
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
        VStack(spacing: 6) {
            DSEyebrow("Partie terminée", color: DSColors.primary)
            winnerTitle
        }
        .padding(.top, DSSpacing.s)
        .padding(.horizontal, DSSpacing.xl)
    }

    @ViewBuilder
    private var winnerTitle: some View {
        if let winner = viewModel.winner {
            (Text(winner.nickname).foregroundColor(DSColors.primary) + Text(" rafle\nla soirée."))
                .font(DSTypography.display(32, weight: .bold))
                .foregroundStyle(DSColors.text)
                .multilineTextAlignment(.center)
                .tracking(-0.6)
        } else {
            Text("Partie terminée")
                .font(DSTypography.displayMedium)
                .foregroundStyle(DSColors.text)
        }
    }

    private var bottomActions: some View {
        GeometryReader { geo in
            let totalWidth = geo.size.width
            let ratio: CGFloat = 1.0 / 2.4
            let homeWidth = totalWidth * ratio - DSSpacing.xs / 2

            HStack(spacing: DSSpacing.xs + 2) {
                DSGhostButton("Accueil") {
                    Task {
                        await viewModel.tapHome()
                        onGoHome()
                    }
                }
                .frame(width: homeWidth)

                DSPrimaryButton(
                    "Rejouer",
                    icon: "arrow.clockwise",
                    isLoading: viewModel.isRequestingReplay
                ) {
                    Task { await viewModel.tapReplay() }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 56)
    }
}
