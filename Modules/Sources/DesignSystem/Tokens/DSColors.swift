import SwiftUI
import UIKit

/// Palette WhoDroppedIt — Light & Dark adaptatifs via UIColor dynamic provider.
///
/// Les tokens sont issus de `tokens.jsx` (handoff Claude Design) et leur rôle
/// peut changer selon le mode (ex. primary devient l'accent inversé en dark).
public enum DSColors {

    // MARK: - Adaptive (Light/Dark)

    /// Bouton principal, CTA fort. Light: violet ; Dark: lavande pour le contraste.
    public static let primary = adaptive(
        light: hex(0x5E2BFF),
        dark: hex(0xD1B3FF)
    )

    /// CTA alternatif. Light: vert mint ; Dark: violet (inversion).
    public static let secondary = adaptive(
        light: hex(0x00F0B5),
        dark: hex(0x5E2BFF)
    )

    /// Focus, surbrillance, status "ready". Light: lavande ; Dark: vert mint.
    public static let accent = adaptive(
        light: hex(0xD1B3FF),
        dark: hex(0x00F0B5)
    )

    /// Fond d'écran principal.
    public static let background = adaptive(
        light: hex(0xF4F2F7),
        dark: hex(0x0D0914)
    )

    /// Surface "élevée" (cartes, modales).
    public static let surface = adaptive(
        light: .white,
        dark: hex(0x171121)
    )

    /// Surface "enfoncée" (champ, fond input).
    public static let surfaceSunken = adaptive(
        light: hex(0xE9E6EF),
        dark: hex(0x08050E)
    )

    /// Texte principal — contraste max.
    public static let text = adaptive(
        light: hex(0x0D0914),
        dark: hex(0xF4F2F7)
    )

    /// Texte secondaire — labels, sous-titres.
    public static let textMuted = adaptive(
        light: hex(0x0D0914).withAlphaComponent(0.55),
        dark: hex(0xF4F2F7).withAlphaComponent(0.6)
    )

    /// Texte tertiaire — placeholders, chevrons.
    public static let textFaint = adaptive(
        light: hex(0x0D0914).withAlphaComponent(0.35),
        dark: hex(0xF4F2F7).withAlphaComponent(0.32)
    )

    /// Bordures discrètes.
    public static let stroke = adaptive(
        light: hex(0x0D0914).withAlphaComponent(0.08),
        dark: hex(0xF4F2F7).withAlphaComponent(0.08)
    )

    /// Erreurs, badges "wrong".
    public static let danger = adaptive(
        light: hex(0xFF3D6E),
        dark: hex(0xFF5577)
    )

    /// Bon vote, succès.
    public static let success = Color(hex(0x22D27E))

    // MARK: - Helpers

    private static func adaptive(light: UIColor, dark: UIColor) -> Color {
        Color(UIColor { trait in
            trait.userInterfaceStyle == .dark ? dark : light
        })
    }

    private static func hex(_ rgb: UInt32) -> UIColor {
        UIColor(
            red: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: 1
        )
    }
}

private extension Color {
    init(_ uiColor: UIColor) { self = Color(uiColor: uiColor) }
}
