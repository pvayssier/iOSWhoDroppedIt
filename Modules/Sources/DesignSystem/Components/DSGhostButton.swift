import SwiftUI

/// Bouton ghost — bordure stroke, fond transparent.
public struct DSGhostButton: View {
    private let title: String
    private let action: () -> Void

    public init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title)
                .font(DSTypography.displayBody)
                .foregroundStyle(DSColors.text)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .overlay(
                    RoundedRectangle(cornerRadius: DSRadius.button)
                        .stroke(DSColors.stroke, lineWidth: 1.5)
                )
        }
    }
}
