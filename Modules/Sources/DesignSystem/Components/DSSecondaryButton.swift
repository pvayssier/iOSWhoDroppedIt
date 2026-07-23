import SwiftUI

/// CTA secondaire — fill Secondary (vert mint en light), texte foncé.
public struct DSSecondaryButton: View {
    private let title: String
    private let icon: String?
    private let action: () -> Void

    public init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: DSSpacing.xs) {
                if let icon { Image(systemName: icon) }
                Text(title).font(DSTypography.displayBody)
            }
            .foregroundStyle(DSColors.text)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(DSColors.secondary)
            .clipShape(RoundedRectangle(cornerRadius: DSRadius.button))
            .shadow(color: DSColors.secondary.opacity(0.45), radius: 24, x: 0, y: 12)
        }
    }
}
