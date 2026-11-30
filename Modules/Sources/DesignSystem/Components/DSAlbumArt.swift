import SwiftUI

public struct DSAlbumArt: View {
    private let size: CGFloat
    private let hue: Double

    public init(size: CGFloat = 64, hue: Double = 290) {
        self.size = size
        self.hue = hue
    }

    public var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(hue: hue / 360, saturation: 0.8, brightness: 0.6),
                    Color(hue: ((hue + 40).truncatingRemainder(dividingBy: 360)) / 360, saturation: 0.7, brightness: 0.35),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(RadialGradient(
                    colors: [
                        Color(hue: ((hue + 80).truncatingRemainder(dividingBy: 360)) / 360, saturation: 0.6, brightness: 0.85),
                        Color(hue: ((hue + 40).truncatingRemainder(dividingBy: 360)) / 360, saturation: 0.7, brightness: 0.35),
                    ],
                    center: .init(x: 0.3, y: 0.3),
                    startRadius: 0,
                    endRadius: size * 0.25
                ))
                .frame(width: size * 0.5, height: size * 0.5)

            Circle()
                .fill(Color(red: 0.05, green: 0.04, blue: 0.08))
                .frame(width: size * 0.15, height: size * 0.15)
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 4)
    }
}
