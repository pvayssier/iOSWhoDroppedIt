import SwiftUI
import FeatureRoom
import DesignSystem

/// Grille de vote — alimentée par les vrais players de la RoomSession.
/// La carte du joueur local est remplacée par DSYouCard (non votable).
struct GamePlayerGrid: View {
    let players: [Player]
    let localNickname: String?
    let votedSocketId: String?
    let disabled: Bool
    let onVote: (_ socketId: String) -> Void

    private let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.s) {
            HStack {
                DSEyebrow(disabled ? "Vote impossible" : "Touche une carte pour voter")
                Spacer()
            }

            LazyVGrid(columns: gridColumns, spacing: 10) {
                ForEach(Array(players.enumerated()), id: \.element.id) { idx, player in
                    if player.nickname == localNickname {
                        DSYouCard(data: data(for: player, idx: idx, isYou: true))
                    } else {
                        let isSelected = votedSocketId == player.socketId
                        DSPlayerCard(
                            data: data(for: player, idx: idx, isYou: false),
                            state: isSelected ? .selected : .idle
                        )
                        .opacity(disabled ? 0.5 : 1)
                        .onTapGesture {
                            guard !disabled else { return }
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                onVote(player.socketId)
                            }
                        }
                    }
                }
            }
        }
    }

    private func data(for player: Player, idx: Int, isYou: Bool) -> DSPlayerCardData {
        DSPlayerCardData(
            initials: String(player.nickname.prefix(1)),
            name: player.nickname,
            hue: hue(for: idx),
            isReady: true,
            isYou: isYou
        )
    }

    private func hue(for index: Int) -> Double {
        Double((index * 67) % 360)
    }
}
