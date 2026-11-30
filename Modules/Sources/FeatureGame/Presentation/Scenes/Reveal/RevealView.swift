import SwiftUI
import Core
import DesignSystem
import FeatureRoom

public struct RevealView: View {
    @State private var viewModel: RevealViewModel
    @State private var revealedFlipped: Bool = false

    public init(roomCode: String, isHost: Bool) {
        self._viewModel = State(initialValue: RevealViewModel(roomCode: roomCode, isHost: isHost))
    }

    public var body: some View {
        ZStack {
            DSColors.background.ignoresSafeArea()
            DSNeonAmbience(intensity: 0.8)

            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(spacing: DSSpacing.l) {
                        grid
                    }
                    .padding(.horizontal, DSSpacing.screenHorizontal)
                    .padding(.top, DSSpacing.l)
                    .padding(.bottom, 360)
                }
            }

            VStack {
                Spacer()
                RevealScoreboardSheet(
                    entries: viewModel.scoreboardEntries,
                    isHost: viewModel.isHost,
                    isAdvancing: viewModel.isAdvancing
                ) {
                    Task { await viewModel.goNextRound() }
                }
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .navigationBarHidden(true)
        .onAppear { runFlip() }
        .onChange(of: viewModel.reveal?.trackId) { _, _ in runFlip() }
        .alert("Erreur", isPresented: errorBinding) {
            Button("OK") { viewModel.clearError() }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private func runFlip() {
        revealedFlipped = false
        withAnimation(.spring(response: 0.6, dampingFraction: 0.85).delay(0.4)) {
            revealedFlipped = true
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
            DSEyebrow("Révélation", color: DSColors.primary)
            revealTitle
        }
        .padding(.top, DSSpacing.s)
        .padding(.horizontal, DSSpacing.screenHorizontal)
    }

    @ViewBuilder
    private var revealTitle: some View {
        if let dropper = viewModel.dropper {
            (Text("C'était ") + Text(dropper.nickname).foregroundColor(DSColors.primary) + Text(" qui a drop."))
                .font(DSTypography.displayMedium)
                .foregroundStyle(DSColors.text)
                .multilineTextAlignment(.center)
        } else {
            Text("Round révélé")
                .font(DSTypography.displayMedium)
                .foregroundStyle(DSColors.text)
        }
    }

    private var grid: some View {
        LazyVGrid(columns: gridColumns, spacing: 10) {
            ForEach(viewModel.revealedPlayers) { entry in
                if entry.isDropper {
                    RevealedCard(
                        angle: revealedFlipped ? 180 : 0,
                        data: cardData(for: entry),
                        pointsDelta: viewModel.pointsDelta(for: entry.player),
                        albumCoverURL: viewModel.track?.albumCoverURL
                    )
                } else {
                    DSPlayerCard(
                        data: cardData(for: entry),
                        state: .idle,
                        badge: entry.wasWronglyAccused ? .wrong : nil
                    )
                }
            }
        }
    }

    private let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)

    private func cardData(for entry: RevealedPlayer) -> DSPlayerCardData {
        DSPlayerCardData(
            initials: String(entry.player.nickname.prefix(1)),
            name: entry.player.nickname,
            hue: Double((entry.index * 67) % 360),
            isReady: true,
            isYou: entry.player.nickname == viewModel.localNickname
        )
    }
}
