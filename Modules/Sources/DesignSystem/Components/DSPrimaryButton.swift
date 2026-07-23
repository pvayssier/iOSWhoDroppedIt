import SwiftUI

/// CTA principal — fill Primary, hauteur 56, radius 18, halo coloré.
public struct DSPrimaryButton: View {
    private let title: String
    private let icon: String?
    private let isLoading: Bool
    private let action: () -> Void

    public init(_ title: String, icon: String? = nil, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.isLoading = isLoading
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: DSSpacing.xs) {
                if isLoading {
                    ProgressView().tint(.white)
                } else if let icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .font(DSTypography.displayBody)
            }
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(DSColors.primary)
            .clipShape(RoundedRectangle(cornerRadius: DSRadius.button))
            .shadow(color: DSColors.primary.opacity(0.35), radius: 24, x: 0, y: 12)
        }
        .disabled(isLoading)
    }
}

#Preview {
    VStack(spacing: DSSpacing.m) {
        DSPrimaryButton("Lancer la partie") {}
        DSPrimaryButton("Connexion…", isLoading: true) {}
    }
    .padding()
    .background(DSColors.background)
}
