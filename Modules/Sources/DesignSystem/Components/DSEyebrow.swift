import SwiftUI

/// Label "eyebrow" — petite majuscule trackée au-dessus des sections.
/// Récurrent dans les maquettes ("Code d'invitation", "Joueurs · 6/12").
public struct DSEyebrow: View {
    private let text: String
    private let color: Color?

    public init(_ text: String, color: Color? = nil) {
        self.text = text
        self.color = color
    }

    public var body: some View {
        Text(text.uppercased())
            .font(DSTypography.displayCaption)
            .tracking(1.6)
            .foregroundStyle(color ?? DSColors.textMuted)
    }
}
