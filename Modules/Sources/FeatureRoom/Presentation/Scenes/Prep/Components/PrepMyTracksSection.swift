import SwiftUI
import DesignSystem

/// Section "Mes musiques" — eyebrow + counter + liste de slots (remplis/vides).
struct PrepMyTracksSection: View {
    let slots: [PrepSlot]
    let filledCount: Int
    let maxTracks: Int
    let onRemove: (_ trackId: String) -> Void
    let onAdd: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.s) {
            HStack {
                DSEyebrow("Mes musiques")
                Spacer()
                Text("\(filledCount) / \(maxTracks)")
                    .font(DSTypography.displayCaption)
                    .foregroundStyle(DSColors.primary)
            }
            .padding(.horizontal, DSSpacing.xxs)

            VStack(spacing: DSSpacing.xs + 2) {
                ForEach(slots) { slot in
                    switch slot {
                    case .filled(let track):
                        PrepTrackRow(track: track) {
                            onRemove(track.id)
                        }
                        .transition(.scale.combined(with: .opacity))
                    case .empty:
                        PrepEmptySlot(onTap: onAdd)
                            .transition(.opacity)
                    }
                }
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: slots)
        }
    }
}
