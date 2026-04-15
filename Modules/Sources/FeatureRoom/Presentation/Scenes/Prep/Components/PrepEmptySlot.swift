import SwiftUI
import DesignSystem

/// Slot vide dashed dans "Mes musiques" — tap → ouvre sheet Search.
struct PrepEmptySlot: View {
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: DSSpacing.s) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(DSColors.primary)
                    .frame(width: 48, height: 48)
                    .background(DSColors.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                Text("Ajouter un morceau")
                    .font(DSTypography.displayBody)
                    .foregroundStyle(DSColors.primary)
                Spacer()
            }
            .padding(.horizontal, DSSpacing.s + 2)
            .padding(.vertical, 14)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                    .foregroundStyle(DSColors.stroke)
            )
        }
        .buttonStyle(.plain)
    }
}
