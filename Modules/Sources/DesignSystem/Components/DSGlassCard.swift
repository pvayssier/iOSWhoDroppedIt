import SwiftUI

/// Container "glass morphism" — fond translucide + blur + bordure subtile.
/// Reproduit le pattern <Glass> du handoff.
public struct DSGlassCard<Content: View>: View {
    private let radius: CGFloat
    private let content: () -> Content

    public init(radius: CGFloat = DSRadius.glass, @ViewBuilder content: @escaping () -> Content) {
        self.radius = radius
        self.content = content
    }

    public var body: some View {
        content()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: radius))
            .overlay(
                RoundedRectangle(cornerRadius: radius)
                    .stroke(DSColors.stroke, lineWidth: 1)
            )
            .shadow(color: DSColors.primary.opacity(0.08), radius: 30, x: 0, y: 24)
    }
}
