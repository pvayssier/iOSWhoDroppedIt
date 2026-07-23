import SwiftUI
import DesignSystem

/// Carte du vrai dropper — bordure Primary, badge "+5 pts", album art au lieu d'avatar.
struct RevealedCard: View {
    let data: DSPlayerCardData
    let pointsDelta: Int

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: DSRadius.card)
                .fill(DSColors.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: DSRadius.card)
                        .stroke(DSColors.primary, lineWidth: 2)
                )
                .shadow(color: DSColors.primary.opacity(0.3), radius: 40, y: 16)

            VStack(spacing: DSSpacing.xs) {
                DSAlbumArt(size: 64, hue: data.hue)
                Text(data.name)
                    .font(DSTypography.displaySmall)
                    .foregroundStyle(DSColors.text)
                    .lineLimit(1)
            }
            .padding(DSSpacing.s)

            Text("+\(pointsDelta) pts")
                .font(DSTypography.displayMicro)
                .tracking(1)
                .foregroundStyle(.white)
                .padding(.horizontal, DSSpacing.xxs)
                .padding(.vertical, 3)
                .background(DSColors.primary, in: RoundedRectangle(cornerRadius: 6))
                .shadow(color: DSColors.primary.opacity(0.4), radius: 6)
                .padding(DSSpacing.xs)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}
