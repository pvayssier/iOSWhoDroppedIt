import SwiftUI
import DesignSystem

/// Bandeau "Joueurs prêts" — eyebrow + counter secondary + grille d'avatars.
/// Chaque avatar est opacity 0.4 si pas prêt, avec badge check sinon.
struct PrepReadyStrip: View {
    let players: [Player]
    let readyCount: Int
    let totalCount: Int

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.s) {
            HStack {
                DSEyebrow("Joueurs prêts")
                Spacer()
                HStack(spacing: 5) {
                    Circle()
                        .fill(DSColors.secondary)
                        .frame(width: 6, height: 6)
                        .shadow(color: DSColors.secondary, radius: 4)
                    Text("\(readyCount) / \(totalCount)")
                        .font(DSTypography.displayCaption)
                        .foregroundStyle(DSColors.secondary)
                }
            }
            .padding(.horizontal, DSSpacing.xxs)

            LazyVGrid(columns: columns, spacing: DSSpacing.s) {
                ForEach(Array(players.enumerated()), id: \.element.id) { idx, player in
                    PrepReadyAvatar(
                        initials: String(player.nickname.prefix(1)),
                        hue: hue(for: idx),
                        isReady: player.isReady
                    )
                }
            }
        }
    }

    private func hue(for index: Int) -> Double {
        Double((index * 67) % 360)
    }
}

private struct PrepReadyAvatar: View {
    let initials: String
    let hue: Double
    let isReady: Bool

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            DSAvatar(initials: initials, hue: hue, size: 44)
                .opacity(isReady ? 1 : 0.4)

            if isReady {
                Image(systemName: "checkmark")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 16, height: 16)
                    .background(DSColors.secondary, in: Circle())
                    .overlay(Circle().stroke(DSColors.background, lineWidth: 2))
                    .offset(x: 2, y: 2)
            }
        }
        .frame(maxWidth: .infinity)
        .animation(.spring(response: 0.3, dampingFraction: 0.75), value: isReady)
    }
}
