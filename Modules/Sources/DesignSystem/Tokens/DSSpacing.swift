import Foundation
import CoreGraphics

/// Grille d'espacement 4-points — basée sur l'observation des maquettes.
public enum DSSpacing {
    public static let xxs: CGFloat = 4
    public static let xs: CGFloat = 8
    public static let s: CGFloat = 12
    public static let m: CGFloat = 16
    public static let l: CGFloat = 20
    public static let xl: CGFloat = 28
    public static let xxl: CGFloat = 40

    /// Padding horizontal récurrent dans les maquettes (écrans pleins).
    public static let screenHorizontal: CGFloat = 20
}

/// Rayons standards des cartes et boutons.
public enum DSRadius {
    public static let small: CGFloat = 12
    public static let button: CGFloat = 18      // PrimaryButton
    public static let card: CGFloat = 22        // PlayerCard
    public static let glass: CGFloat = 24       // Glass containers
    public static let sheet: CGFloat = 28       // Bottom sheets
    public static let pill: CGFloat = 999       // Capsules / chips
}
