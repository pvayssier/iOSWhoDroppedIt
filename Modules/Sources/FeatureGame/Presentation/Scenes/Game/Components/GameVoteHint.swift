import SwiftUI
import DesignSystem

struct GameVoteHint: View {
    let votedPlayerName: String?

    var body: some View {
        HStack(spacing: DSSpacing.s) {
            Image(systemName: "info.circle").foregroundStyle(DSColors.primary)
            Group {
                if let voted = votedPlayerName {
                    Text("Vote pour ")
                        + Text(voted).bold().foregroundColor(DSColors.primary)
                        + Text(". Tu peux changer tant que le chrono tourne.")
                } else {
                    Text("Touche une carte pour donner ton vote.")
                }
            }
            .font(DSTypography.bodySmall)
            .foregroundStyle(DSColors.text)
        }
        .padding(.horizontal, DSSpacing.s + 2)
        .padding(.vertical, DSSpacing.s)
        .background(DSColors.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(DSColors.primary.opacity(0.15), lineWidth: 1))
    }
}
