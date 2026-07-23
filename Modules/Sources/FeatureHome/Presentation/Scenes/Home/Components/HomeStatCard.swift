import SwiftUI
import DesignSystem

/// Petite carte de stat (Parties / Win rate / Streak) du Home.
struct HomeStatCard: View {
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xxs) {
            Text(value)
                .font(DSTypography.display(22, weight: .bold))
                .foregroundStyle(DSColors.text)
            DSEyebrow(label)
        }
        .padding(DSSpacing.s)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DSColors.surface, in: RoundedRectangle(cornerRadius: DSRadius.small))
        .overlay(
            RoundedRectangle(cornerRadius: DSRadius.small)
                .stroke(DSColors.stroke, lineWidth: 1)
        )
    }
}
