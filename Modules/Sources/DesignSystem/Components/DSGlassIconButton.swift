import SwiftUI

/// Bouton circulaire en ultraThinMaterial — utilisé en top bar des écrans.
public struct DSGlassIconButton: View {
    private let systemImage: String
    private let size: CGFloat
    private let action: () -> Void

    public init(systemImage: String, size: CGFloat = 44, action: @escaping () -> Void) {
        self.systemImage = systemImage
        self.size = size
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(DSColors.text)
                .frame(width: size, height: size)
                .background(.ultraThinMaterial, in: Circle())
                .overlay(Circle().stroke(DSColors.stroke, lineWidth: 1))
        }
    }
}
