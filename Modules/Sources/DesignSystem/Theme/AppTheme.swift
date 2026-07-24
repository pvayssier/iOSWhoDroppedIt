import SwiftUI

/// Préférence de thème choisie par l'utilisateur — override du réglage système.
///
/// Persistée via `@AppStorage(AppTheme.storageKey)` : la racine de l'app lit la
/// valeur et applique `.preferredColorScheme`, l'écran de réglages l'écrit. Le
/// binding UserDefaults partagé synchronise les deux automatiquement.
public enum AppTheme: String, CaseIterable, Identifiable, Sendable {
    case system
    case light
    case dark

    /// Clé UserDefaults partagée entre la racine et le sélecteur.
    public static let storageKey = "wdi.appTheme"

    public var id: String { rawValue }

    /// `nil` = suit le thème du téléphone (pas d'override).
    public var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    public var label: String {
        switch self {
        case .system: return "Système"
        case .light: return "Clair"
        case .dark: return "Sombre"
        }
    }

    public var icon: String {
        switch self {
        case .system: return "iphone"
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        }
    }
}
