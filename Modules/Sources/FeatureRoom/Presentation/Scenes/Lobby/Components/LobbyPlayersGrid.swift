import SwiftUI
import DesignSystem

/// Grille des joueurs présents dans la room.
/// On reçoit la liste depuis l'extérieur pour rester pure View (testable in isolation).
struct LobbyPlayersGrid: View {
    let players: [Player]

    private let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            HStack {
                DSEyebrow("Joueurs · \(players.count) / 12")
                Spacer()
            }
            .padding(.horizontal, DSSpacing.xxs)

            LazyVGrid(columns: gridColumns, spacing: 10) {
                ForEach(Array(players.enumerated()), id: \.element.id) { idx, player in
                    DSPlayerCard(
                        data: DSPlayerCardData(
                            initials: String(player.nickname.prefix(1)),
                            name: player.nickname,
                            hue: hue(for: idx),
                            isReady: true
                        ),
                        state: idx == 0 ? .host : .idle
                    )
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.45, dampingFraction: 0.8), value: players)
        }
    }

    private func hue(for index: Int) -> Double {
        Double((index * 67) % 360)
    }
}
