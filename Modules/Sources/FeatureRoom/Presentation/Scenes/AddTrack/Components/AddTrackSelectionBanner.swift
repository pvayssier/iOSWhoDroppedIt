import SwiftUI
import DesignSystem

/// Bannière qui informe le joueur que sa sélection est verrouillée.
/// Apparaît dès qu'une track est sélectionnée.
struct AddTrackSelectionBanner: View {
    var body: some View {
        HStack(spacing: DSSpacing.s) {
            Image(systemName: "checkmark")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(DSColors.primary, in: Circle())
            (Text("Choix verrouillé. ").bold() + Text("Les autres titres sont grisés.").foregroundColor(DSColors.textMuted))
                .font(DSTypography.bodySmall)
                .foregroundStyle(DSColors.text)
            Spacer()
        }
        .padding(.horizontal, DSSpacing.s + 2)
        .padding(.vertical, DSSpacing.s)
        .background(DSColors.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(DSColors.primary.opacity(0.2), lineWidth: 1))
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}
