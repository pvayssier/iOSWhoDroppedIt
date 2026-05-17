import SwiftUI
import DesignSystem
import FeatureRoom

/// Liste classée des joueurs.
/// Peut afficher tout le monde (rank 1+) en mode "classement complet" ou
/// uniquement les rangs hors podium (4+) en mode "compagnon du podium".
struct RecapStandings: View {
    let entries: [PlayerScore]
    let startRank: Int
    let localNickname: String?
    let title: String?

    init(
        entries: [PlayerScore],
        startRank: Int,
        localNickname: String?,
        title: String? = nil
    ) {
        self.entries = entries
        self.startRank = startRank
        self.localNickname = localNickname
        self.title = title
    }

    var body: some View {
        if entries.isEmpty {
            EmptyView()
        } else {
            VStack(alignment: .leading, spacing: DSSpacing.xs) {
                if let title {
                    DSEyebrow(title)
                        .padding(.horizontal, DSSpacing.xxs)
                }
                VStack(spacing: 0) {
                    ForEach(Array(entries.enumerated()), id: \.element.id) { idx, entry in
                        RecapStandingRow(
                            rank: startRank + idx,
                            player: entry,
                            isYou: entry.nickname == localNickname,
                            isLast: idx == entries.count - 1
                        )
                    }
                }
                .padding(.horizontal, DSSpacing.m)
                .padding(.vertical, DSSpacing.xs)
                .background(DSColors.surface, in: RoundedRectangle(cornerRadius: DSRadius.card))
                .overlay(
                    RoundedRectangle(cornerRadius: DSRadius.card)
                        .stroke(DSColors.stroke, lineWidth: 1)
                )
            }
        }
    }
}

private struct RecapStandingRow: View {
    let rank: Int
    let player: PlayerScore
    let isYou: Bool
    let isLast: Bool

    private var hue: Double { Double((rank * 67) % 360) }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: DSSpacing.s) {
                Text("\(rank)")
                    .font(DSTypography.displaySmall)
                    .foregroundStyle(rank <= 3 ? DSColors.primary : DSColors.textMuted)
                    .frame(width: 22)

                DSAvatar(
                    initials: String(player.nickname.prefix(1)),
                    hue: hue,
                    size: 30
                )

                HStack(spacing: 4) {
                    Text(player.nickname).font(DSTypography.displayBody).foregroundStyle(DSColors.text)
                    if isYou {
                        Text("· vous").font(DSTypography.bodySmall).foregroundStyle(DSColors.textMuted)
                    }
                }

                Spacer()

                Text("\(player.score)")
                    .font(DSTypography.mono(15, weight: .bold))
                    .foregroundStyle(DSColors.text)
                    .frame(minWidth: 30, alignment: .trailing)
            }
            .padding(.vertical, DSSpacing.s)
            .padding(.horizontal, isYou ? DSSpacing.s : 0)
            .background(
                isYou ? DSColors.primary.opacity(0.05) : .clear,
                in: RoundedRectangle(cornerRadius: 12)
            )

            if !isLast {
                Divider().overlay(DSColors.stroke)
            }
        }
    }
}
