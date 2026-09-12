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
                    entries: scoreboardEntries,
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
        // Manche suivante : la vue peut être réutilisée, on rejoue donc le
        // retournement à chaque nouveau titre révélé.
        .onChange(of: viewModel.reveal?.trackId) { _, _ in runFlip() }
        // Note : la transition vers Recap quand gameEnded arrive n'est PAS
        // déclenchée ici. C'est GameFeatureView qui observe
        // session.gameState == .ended et bubble up vers AppCoordinator —
        // ce qui ferme proprement le NavigationStack interne du Game.
        .alert("Erreur", isPresented: errorBinding) {
            Button("OK") { viewModel.clearError() }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    /// Laisse le temps de lire « C'était X qui a drop » avant de retourner la
    /// carte sur la pochette. `dampingFraction` haut = quasi pas de rebond,
    /// sinon la carte repasserait sous les 180° et remontrerait la face joueur.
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
            ForEach(Array(playersWithMeta.enumerated()), id: \.element.player.id) { _, entry in
                if entry.isDropper {
                    RevealedCard(
                        angle: revealedFlipped ? 180 : 0,
                        data: cardData(for: entry.player, idx: entry.idx),
                        pointsDelta: viewModel.reveal?.deltas[entry.player.socketId] ?? 0,
                        albumCoverURL: viewModel.track?.albumCoverURL
                    )
                } else {
                    DSPlayerCard(
                        data: cardData(for: entry.player, idx: entry.idx),
                        state: .idle,
                        badge: entry.badge
                    )
                }
            }
        }
    }

    private let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)

    // MARK: - Derived data

    private struct PlayerMeta {
        let player: Player
        let idx: Int
        let isDropper: Bool
        let badge: DSPlayerCardBadge?
    }

    /// Pour chaque player, calcule s'il est dropper + un badge correct/wrong
    /// si lui-même est le joueur local et qu'on a voté (UX feedback immédiat).
    /// On peut aussi badger TOUS les joueurs qui ont voté (correct/wrong) —
    /// pour l'instant on garde simple : badge uniquement sur la carte qu'on a votée.
    private var playersWithMeta: [PlayerMeta] {
        guard let players = viewModel.session.room?.players, let reveal = viewModel.reveal else {
            return []
        }
        let localPlayer = players.first { $0.nickname == viewModel.localNickname }
        let myVote = localPlayer.flatMap { reveal.votes[$0.socketId] }

        return players.enumerated().map { idx, player in
            let isDropper = player.socketId == reveal.ownerSocketId
            var badge: DSPlayerCardBadge? = nil
            if let voted = myVote, voted == player.socketId, !isDropper {
                // J'ai voté pour ce joueur qui n'est pas le dropper → wrong
                badge = .wrong
            }
            return PlayerMeta(player: player, idx: idx, isDropper: isDropper, badge: badge)
        }
    }

    private var scoreboardEntries: [ScoreboardEntry] {
        let source = viewModel.reveal?.scores ?? []
        let deltas = viewModel.reveal?.deltas ?? [:]
        return source.enumerated().map { idx, score in
            ScoreboardEntry(
                rank: idx + 1,
                socketId: score.socketId,
                name: score.nickname,
                score: score.score,
                delta: deltas[score.socketId] ?? 0,
                isYou: score.nickname == viewModel.localNickname
            )
        }
    }

    private func cardData(for player: Player, idx: Int) -> DSPlayerCardData {
        DSPlayerCardData(
            initials: String(player.nickname.prefix(1)),
            name: player.nickname,
            hue: Double((idx * 67) % 360),
            isReady: true,
            isYou: player.nickname == viewModel.localNickname
        )
    }
}
