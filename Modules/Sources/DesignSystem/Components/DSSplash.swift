import SwiftUI

/// Écran de démarrage animé — prend le relais du launch screen statique iOS
/// (`UILaunchScreen`), qui lui ne peut rien animer.
///
/// Direction "waveform" : un égaliseur 5 barres qui pulse derrière un halo,
/// puis le wordmark qui monte en fondu.
///
/// Purement visuel : c'est l'appelant qui décide combien de temps l'afficher
/// et comment en sortir (cf. `RootView`).
///
/// Accessibilité : sous **Reduce Motion**, rien ne boucle — les barres restent
/// à leur hauteur de repos et le wordmark est visible d'emblée.
public struct DSSplash: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    @State private var isEqualizing = false
    @State private var haloPulse = false
    @State private var showsWordmark = false
    @State private var loaderRun = false

    public init() {}

    /// Hauteurs relatives des barres au repos (maquette : 44/72/100/84/56 %).
    private static let barHeights: [CGFloat] = [0.44, 0.72, 1.0, 0.84, 0.56]
    /// Décalages de phase — sans eux les 5 barres pulseraient à l'unisson.
    private static let barDelays: [Double] = [0, 0.10, 0.20, 0.08, 0.16]

    private static let barMaxHeight: CGFloat = 128
    private static let loaderWidth: CGFloat = 112
    private static let loaderThumb: CGFloat = 45

    public var body: some View {
        ZStack {
            DSColors.background
            DSNeonAmbience(intensity: 0.5)

            VStack(spacing: 0) {
                ZStack {
                    halo
                    equalizer
                }
                .frame(height: 300)

                wordmark
                    .padding(.top, DSSpacing.xl)
                    .opacity(showsWordmark ? 1 : 0)
                    .offset(y: showsWordmark ? 0 : 12)

                baseline
                    .padding(.top, DSSpacing.s)
                    .opacity(showsWordmark ? 1 : 0)
            }

            VStack {
                Spacer()
                loader
                    .padding(.bottom, 58)
            }
        }
        .ignoresSafeArea()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("WhoDroppedIt, chargement")
        .onAppear(perform: startAnimations)
    }

    private func startAnimations() {
        // Sous Reduce Motion on pose l'état final sans jamais l'animer.
        guard !reduceMotion else {
            isEqualizing = true
            showsWordmark = true
            return
        }
        isEqualizing = true
        haloPulse = true
        loaderRun = true
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.25)) {
            showsWordmark = true
        }
    }

    // MARK: - Mark

    /// Le mint de la charte est porté par `accent` en dark et par `secondary`
    /// en light — d'où la bascule explicite plutôt qu'un token unique.
    private var mint: Color {
        colorScheme == .dark ? DSColors.accent : DSColors.secondary
    }

    private var equalizer: some View {
        HStack(alignment: .center, spacing: 10) {
            ForEach(Array(Self.barHeights.enumerated()), id: \.offset) { index, ratio in
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [DSColors.primary, mint],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 18, height: Self.barMaxHeight * ratio)
                    .scaleEffect(y: isEqualizing ? 1 : 0.42, anchor: .center)
                    .animation(
                        reduceMotion
                            ? nil
                            : .easeInOut(duration: 0.575)
                                .repeatForever(autoreverses: true)
                                .delay(Self.barDelays[index]),
                        value: isEqualizing
                    )
            }
        }
        .frame(height: Self.barMaxHeight)
        .shadow(color: mint.opacity(0.55), radius: 18)
        .shadow(color: DSColors.primary.opacity(0.45), radius: 36)
    }

    private var halo: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [DSColors.primary.opacity(0.45), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: 150
                )
            )
            .frame(width: 300, height: 300)
            .blur(radius: 10)
            .scaleEffect(haloPulse ? 1.06 : 0.92)
            .opacity(haloPulse ? 1 : 0.75)
            .animation(
                reduceMotion ? nil : .easeInOut(duration: 1.2).repeatForever(autoreverses: true),
                value: haloPulse
            )
    }

    // MARK: - Wordmark

    private var wordmark: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(DSColors.primary)
                .frame(width: 11, height: 11)
                .shadow(color: DSColors.primary.opacity(0.7), radius: 14)

            HStack(spacing: 0) {
                Text("who")
                Text("·").foregroundStyle(DSColors.primary)
                Text("dropped")
                Text("·").foregroundStyle(DSColors.primary)
                Text("it")
            }
            .font(DSTypography.display(27))
            .foregroundStyle(DSColors.text)
        }
    }

    private var baseline: some View {
        Text("Devine qui vient de drop ce son.")
            .font(DSTypography.bodySmall)
            .foregroundStyle(DSColors.textMuted)
    }

    // MARK: - Loader

    private var loader: some View {
        VStack(spacing: DSSpacing.m) {
            Capsule()
                .fill(DSColors.text.opacity(0.14))
                .frame(width: Self.loaderWidth, height: 3)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [DSColors.primary, mint],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: Self.loaderThumb)
                        // Reduce Motion : une barre partiellement remplie, figée.
                        .offset(x: reduceMotion ? 0 : (loaderRun ? Self.loaderWidth : -Self.loaderThumb))
                        .animation(
                            reduceMotion
                                ? nil
                                : .easeInOut(duration: 1.5).repeatForever(autoreverses: false),
                            value: loaderRun
                        )
                }
                .clipShape(Capsule())

            Text("CHARGEMENT")
                .font(DSTypography.monoSmall)
                .tracking(2)
                .foregroundStyle(DSColors.textMuted)
        }
    }
}

#Preview("Splash — dark") {
    DSSplash().preferredColorScheme(.dark)
}

#Preview("Splash — light") {
    DSSplash().preferredColorScheme(.light)
}
