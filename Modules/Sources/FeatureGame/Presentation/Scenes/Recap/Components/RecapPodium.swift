import SwiftUI
import DesignSystem
import FeatureRoom

/// Podium 2/1/3 avec barres de hauteur dégressive.
/// Le rang 1 (centre) est plus grand + couronne + halo Primary.
struct RecapPodium: View {
    /// Doit avoir au moins 3 entrées (les 3 premiers). Sinon ne s'affiche pas.
    let topThree: [PlayerScore]
    let localNickname: String?

    var body: some View {
        guard topThree.count >= 3 else {
            return AnyView(EmptyView())
        }
        // Ordre visuel : 2e (gauche), 1er (centre), 3e (droite)
        let ordered: [(score: PlayerScore, rank: Int, height: CGFloat)] = [
            (topThree[1], 2, 104),
            (topThree[0], 1, 140),
            (topThree[2], 3, 84),
        ]
        return AnyView(
            HStack(alignment: .bottom, spacing: DSSpacing.xs + 2) {
                ForEach(Array(ordered.enumerated()), id: \.offset) { _, entry in
                    PodiumColumn(
                        player: entry.score,
                        rank: entry.rank,
                        height: entry.height,
                        isYou: entry.score.nickname == localNickname
                    )
                }
            }
            .padding(.horizontal, DSSpacing.l)
        )
    }
}

private struct PodiumColumn: View {
    let player: PlayerScore
    let rank: Int
    let height: CGFloat
    let isYou: Bool

    private var isFirst: Bool { rank == 1 }
    private var hue: Double { Double((rank * 113) % 360) }

    var body: some View {
        VStack(spacing: DSSpacing.xs) {
            if isFirst {
                Image(systemName: "crown.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(DSColors.primary)
            } else {
                Color.clear.frame(height: 18)
            }

            ZStack(alignment: .bottom) {
                DSAvatar(
                    initials: String(player.nickname.prefix(1)),
                    hue: hue,
                    size: isFirst ? 68 : 52
                )
                if isYou {
                    Text("VOUS")
                        .font(DSTypography.displayMicro)
                        .tracking(1)
                        .foregroundStyle(.white)
                        .padding(.horizontal, DSSpacing.xs)
                        .padding(.vertical, 2)
                        .background(DSColors.primary, in: RoundedRectangle(cornerRadius: 6))
                        .offset(y: 8)
                }
            }
            .padding(.bottom, isYou ? 6 : 0)

            Text(player.nickname)
                .font(isFirst ? DSTypography.displayHeading : DSTypography.displaySmall)
                .foregroundStyle(DSColors.text)
                .lineLimit(1)

            Text("\(player.score)")
                .font(DSTypography.mono(isFirst ? 18 : 15, weight: .bold))
                .foregroundStyle(DSColors.primary)
                .padding(.bottom, DSSpacing.xs)

            // Barre de podium
            ZStack(alignment: .top) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        isFirst
                        ? AnyShapeStyle(LinearGradient(
                            colors: [DSColors.primary, DSColors.primary.opacity(0.5)],
                            startPoint: .top,
                            endPoint: .bottom
                        ))
                        : AnyShapeStyle(DSColors.surface)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(isFirst ? .clear : DSColors.stroke, lineWidth: 1)
                    )
                    .shadow(
                        color: isFirst ? DSColors.primary.opacity(0.4) : .clear,
                        radius: 30, y: -8
                    )

                Text("\(rank)")
                    .font(DSTypography.display(isFirst ? 28 : 22, weight: .bold))
                    .foregroundStyle(isFirst ? .white : DSColors.textMuted)
                    .padding(.top, DSSpacing.s)
            }
            .frame(height: height)
        }
        .frame(maxWidth: .infinity)
    }
}
