import SwiftUI
import DesignSystem

/// Timer monospace 64pt avec progress bar gradient.
struct GameTimer: View {
    let remainingSec: Int
    let totalSec: Int

    var body: some View {
        VStack(spacing: DSSpacing.s) {
            DSEyebrow("Qui a drop ce son ?")
            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text("\(remainingSec)")
                    .font(DSTypography.monoTimer)
                    .foregroundStyle(DSColors.primary)
                    .contentTransition(.numericText())
                    .shadow(color: DSColors.primary.opacity(0.35), radius: 24)
                Text("s").font(DSTypography.display(22, weight: .semibold)).foregroundStyle(DSColors.textMuted)
            }
            .animation(.easeInOut, value: remainingSec)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(DSColors.text.opacity(0.06))
                    Capsule()
                        .fill(LinearGradient(colors: [DSColors.primary, DSColors.accent], startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * CGFloat(remainingSec) / CGFloat(max(totalSec, 1)))
                        .shadow(color: DSColors.primary.opacity(0.5), radius: 8)
                }
            }
            .frame(maxWidth: 220, maxHeight: 4)
        }
    }
}
