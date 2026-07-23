import SwiftUI
import DesignSystem

struct AddTrackSuggestionChips: View {
    let suggestions: [String]
    let onSelect: (String) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DSSpacing.xs) {
                ForEach(suggestions, id: \.self) { chip in
                    Button { onSelect(chip) } label: {
                        Text(chip)
                            .font(DSTypography.displayCaption)
                            .foregroundStyle(DSColors.textMuted)
                            .padding(.horizontal, DSSpacing.s + 2)
                            .padding(.vertical, DSSpacing.xs)
                            .background(DSColors.surface, in: Capsule())
                            .overlay(Capsule().stroke(DSColors.stroke, lineWidth: 1))
                    }
                }
            }
        }
    }
}
