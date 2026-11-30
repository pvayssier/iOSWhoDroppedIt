import SwiftUI
import DesignSystem

struct HomeCTACard: View {
    let title: String
    let subtitle: String
    let iconName: String
    let background: Color
    let foreground: Color
    let iconBackground: Color
    var iconForeground: Color = .white
    var strokeColor: Color = .clear

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(DSTypography.displayTitle)
                Text(subtitle).font(DSTypography.bodySmall).opacity(0.7)
            }
            Spacer()
            Image(systemName: iconName)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(iconForeground)
                .frame(width: 56, height: 56)
                .background(iconBackground, in: Circle())
        }
        .foregroundStyle(foreground)
        .padding(.horizontal, DSSpacing.l)
        .padding(.vertical, DSSpacing.m)
        .frame(height: 96)
        .background(background, in: RoundedRectangle(cornerRadius: DSRadius.card))
        .overlay(
            RoundedRectangle(cornerRadius: DSRadius.card)
                .stroke(strokeColor, lineWidth: 1)
        )
    }
}
