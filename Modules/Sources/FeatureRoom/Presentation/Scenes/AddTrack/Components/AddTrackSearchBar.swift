import SwiftUI
import DesignSystem

struct AddTrackSearchBar: View {
    @Binding var query: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(DSColors.textMuted)
            TextField("Rechercher un titre, artiste…", text: $query)
                .font(DSTypography.body)
                .foregroundStyle(DSColors.text)
                .submitLabel(.search)
                .autocorrectionDisabled()
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(DSColors.textMuted)
                        .frame(width: 26, height: 26)
                        .background(DSColors.text.opacity(0.06), in: Circle())
                }
            }
        }
        .padding(.horizontal, DSSpacing.m)
        .frame(height: 52)
        .background(DSColors.surface, in: RoundedRectangle(cornerRadius: DSRadius.small))
        .overlay(RoundedRectangle(cornerRadius: DSRadius.small).stroke(DSColors.stroke, lineWidth: 1))
    }
}
