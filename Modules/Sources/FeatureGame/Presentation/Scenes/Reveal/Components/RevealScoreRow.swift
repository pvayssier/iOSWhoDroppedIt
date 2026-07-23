import SwiftUI
import DesignSystem

/// Ligne du scoreboard (rangs 4+). La ligne "vous" est surlignée Primary.
struct RevealScoreRow: View {
    let entry: ScoreboardEntry

    var body: some View {
        HStack(spacing: DSSpacing.s) {
            Text("\(entry.rank)")
                .font(DSTypography.displaySmall)
                .foregroundStyle(DSColors.textMuted)
                .frame(width: 22)
            DSAvatar(initials: entry.initials, hue: entry.hue, size: 28)
            HStack(spacing: 4) {
                Text(entry.name).font(DSTypography.displayBody).foregroundStyle(DSColors.text)
                if entry.isYou {
                    Text("· vous").font(DSTypography.bodySmall).foregroundStyle(DSColors.textMuted)
                }
            }
            Spacer()
            if entry.delta > 0 {
                Text("+\(entry.delta)")
                    .font(DSTypography.displayCaption)
                    .foregroundStyle(DSColors.success)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(DSColors.success.opacity(0.15), in: RoundedRectangle(cornerRadius: 6))
            }
            Text("\(entry.score)")
                .font(DSTypography.displayBody)
                .foregroundStyle(DSColors.text)
                .frame(minWidth: 26, alignment: .trailing)
        }
        .padding(.horizontal, entry.isYou ? DSSpacing.s : DSSpacing.xxs)
        .padding(.vertical, DSSpacing.xs + 2)
        .background(
            entry.isYou ? DSColors.primary.opacity(0.05) : .clear,
            in: RoundedRectangle(cornerRadius: 12)
        )
    }
}
