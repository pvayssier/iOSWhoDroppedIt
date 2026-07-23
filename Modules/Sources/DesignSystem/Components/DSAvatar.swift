import SwiftUI

/// Avatar circulaire avec initiales + gradient personnalisé par "hue".
/// Permet à chaque joueur d'avoir une couleur stable sans assets graphiques.
public struct DSAvatar: View {
    private let initials: String
    private let size: CGFloat
    private let hue: Double

    public init(initials: String, hue: Double = 270, size: CGFloat = 64) {
        self.initials = String(initials.prefix(2)).uppercased()
        self.size = size
        self.hue = hue
    }

    public var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(hue: hue / 360, saturation: 0.7, brightness: 0.75),
                    Color(hue: ((hue + 30).truncatingRemainder(dividingBy: 360)) / 360, saturation: 0.85, brightness: 0.55),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Text(initials)
                .font(.system(size: size * 0.36, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
    }
}

#Preview {
    HStack {
        DSAvatar(initials: "L", hue: 290)
        DSAvatar(initials: "M", hue: 160)
        DSAvatar(initials: "Y", hue: 340)
    }
    .padding()
}
