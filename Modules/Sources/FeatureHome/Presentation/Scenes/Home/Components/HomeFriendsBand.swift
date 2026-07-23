import SwiftUI
import DesignSystem

/// Bandeau "amis en ligne" en bas du Home — glass card avec CTA "Rejoindre".
struct HomeFriendsBand: View {
    var body: some View {
        DSGlassCard(radius: 18) {
            HStack(spacing: DSSpacing.s) {
                Circle()
                    .fill(DSColors.primary)
                    .frame(width: 8, height: 8)
                    .shadow(color: DSColors.primary, radius: 4)
                VStack(alignment: .leading, spacing: 1) {
                    DSEyebrow("3 amis en ligne")
                    Text("Marco a créé « afterhours »")
                        .font(DSTypography.bodySmall)
                        .foregroundStyle(DSColors.text)
                }
                Spacer()
                Text("Rejoindre")
                    .font(DSTypography.displayCaption)
                    .foregroundStyle(DSColors.background)
                    .padding(.horizontal, DSSpacing.s)
                    .padding(.vertical, DSSpacing.xs)
                    .background(DSColors.text, in: RoundedRectangle(cornerRadius: 12))
            }
            .padding(DSSpacing.s)
        }
    }
}
