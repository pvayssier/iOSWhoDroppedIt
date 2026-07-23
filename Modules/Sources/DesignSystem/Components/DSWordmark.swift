import SwiftUI

/// "who·dropped·it" — logo wordmark avec point néon.
public struct DSWordmark: View {
    private let size: CGFloat

    public init(size: CGFloat = 22) {
        self.size = size
    }

    public var body: some View {
        HStack(spacing: DSSpacing.xs) {
            Circle()
                .fill(DSColors.primary)
                .frame(width: size * 0.42, height: size * 0.42)
                .shadow(color: DSColors.primary, radius: size * 0.5)
            HStack(spacing: 0) {
                Text("who")
                Text("·").foregroundStyle(DSColors.primary)
                Text("dropped")
                Text("·").foregroundStyle(DSColors.primary)
                Text("it")
            }
            .font(DSTypography.display(size, weight: .bold))
            .foregroundStyle(DSColors.text)
            .tracking(0.5)
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        DSWordmark(size: 20)
        DSWordmark(size: 24)
    }
    .padding()
}
