import SwiftUI

/// Échelle typographique inspirée du handoff Claude Design :
///   - Display = Space Grotesk (titres, CTAs) → fallback `.rounded` (SF Pro Rounded)
///   - Body    = Inter (corps) → fallback `.default` (SF Pro)
///   - Mono    = JetBrains Mono (code room, chrono) → fallback `.monospaced` (SF Mono)
///
/// Pour activer les vraies polices :
///   1. Ajoute les .otf dans `iOSWhoDroppedIt/Resources/Fonts/`.
///   2. Déclare-les dans Info.plist (clé `UIAppFonts`).
///   3. Remplace les `.system(...)` ci-dessous par `.custom("SpaceGrotesk-Bold", size:)`.
public enum DSTypography {

    // MARK: - Display (Space Grotesk)

    public static func display(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    public static let displayHero: Font = display(42, weight: .bold)        // Home greeting
    public static let displayLarge: Font = display(38, weight: .bold)       // Auth title
    public static let displayMedium: Font = display(26, weight: .bold)      // Reveal title
    public static let displayTitle: Font = display(22, weight: .bold)       // Section titles
    public static let displayHeading: Font = display(18, weight: .bold)     // Card heading
    public static let displayBody: Font = display(15, weight: .semibold)    // Button text
    public static let displaySmall: Font = display(13, weight: .semibold)   // Player name
    public static let displayCaption: Font = display(11, weight: .semibold) // Eyebrow / uppercase labels
    public static let displayMicro: Font = display(9, weight: .bold)        // HOST badge, +5 pts

    // MARK: - Body (Inter)

    public static let body: Font = .system(size: 15, weight: .regular)
    public static let bodySmall: Font = .system(size: 13, weight: .regular)
    public static let bodyMicro: Font = .system(size: 12, weight: .regular)

    // MARK: - Mono (JetBrains Mono)

    public static func mono(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }

    public static let monoTimer: Font = mono(64, weight: .bold)        // Game timer
    public static let monoCode: Font = mono(64, weight: .bold)         // Room code
    public static let monoSmall: Font = mono(13, weight: .semibold)
}
