import SwiftUI

/// Ambiance néon clubbing — gradients radiaux flous en background des écrans.
/// À placer en premier dans le ZStack racine, derrière tout le contenu.
public struct DSNeonAmbience: View {
    private let intensity: Double

    public init(intensity: Double = 1.0) {
        self.intensity = intensity
    }

    public var body: some View {
        GeometryReader { geo in
            ZStack {
                // Halo principal (violet/lavande)
                Circle()
                    .fill(DSColors.primary.opacity(0.45 * intensity))
                    .frame(width: 360, height: 360)
                    .blur(radius: 60)
                    .offset(x: -geo.size.width * 0.3, y: -geo.size.height * 0.25)

                // Halo accent (mint en dark, lavande en light)
                Circle()
                    .fill(DSColors.accent.opacity(0.35 * intensity))
                    .frame(width: 420, height: 420)
                    .blur(radius: 70)
                    .offset(x: geo.size.width * 0.35, y: geo.size.height * 0.35)
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }
}
