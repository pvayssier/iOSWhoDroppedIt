import SwiftUI

public struct DSYouCard: View {
    private let data: DSPlayerCardData

    public init(data: DSPlayerCardData) {
        self.data = data
    }

    public var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: DSRadius.card)
                .fill(DSColors.text.opacity(0.025))
                .overlay(
                    RoundedRectangle(cornerRadius: DSRadius.card)
                        .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                        .foregroundStyle(DSColors.stroke)
                )

            VStack(spacing: DSSpacing.xs) {
                DSAvatar(initials: data.initials, hue: data.hue, size: 64)
                    .opacity(0.5)
                Text("\(data.name) · ne peux pas")
                    .font(DSTypography.displaySmall)
                    .foregroundStyle(DSColors.textMuted)
                    .lineLimit(1)
            }
            .padding(DSSpacing.s)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}
