import SwiftUI
import DesignSystem

/// Carte du podium (top 3) du scoreboard.
/// rank=1 = surlignée Primary, autres = neutre.
struct RevealPodiumCard: View {
    let entry: ScoreboardEntry

    private var isFirst: Bool { entry.rank == 1 }

    var body: some View {
        VStack(spacing: DSSpacing.xs) {
            DSAvatar(initials: entry.initials, hue: entry.hue, size: 42)
            Text(entry.name)
                .font(DSTypography.displayCaption)
                .foregroundStyle(DSColors.text)
                .lineLimit(1)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(entry.score)").font(DSTypography.displayHeading).foregroundStyle(DSColors.text)
                if entry.delta > 0 {
                    Text("+\(entry.delta)")
                        .font(DSTypography.displayCaption)
                        .foregroundStyle(DSColors.success)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DSSpacing.s + 2)
        .background(
            (isFirst ? DSColors.primary.opacity(0.08) : DSColors.text.opacity(0.03)),
            in: RoundedRectangle(cornerRadius: 18)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(isFirst ? DSColors.primary.opacity(0.25) : DSColors.stroke, lineWidth: isFirst ? 1.5 : 1)
        )
        .overlay(alignment: .top) {
            Text("\(entry.rank)")
                .font(DSTypography.displayCaption)
                .foregroundStyle(isFirst ? .white : DSColors.text)
                .frame(width: 24, height: 24)
                .background(isFirst ? DSColors.primary : DSColors.surface, in: Circle())
                .overlay(Circle().stroke(isFirst ? .clear : DSColors.stroke, lineWidth: 1))
                .offset(y: -10)
        }
    }
}
