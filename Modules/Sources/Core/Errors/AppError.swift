import Foundation

/// Hiérarchie d'erreurs applicatives — exposée à la couche Presentation.
///
/// Convention : les erreurs réseau brutes (URLError, decoding errors) sont
/// mappées dans la couche Data vers ces cas génériques. La Presentation n'a
/// jamais à connaître le détail HTTP/Codable — elle n'affiche que `userMessage`.
public enum AppError: Error, Sendable, Equatable {
    /// Pas de connexion ou timeout.
    case network

    /// Le serveur a répondu mais avec un statut d'erreur.
    case server(statusCode: Int)

    /// Réponse mal formée / non parsable.
    case decoding

    /// Ressource demandée introuvable (404 fonctionnel).
    case notFound

    /// Erreur d'authentification (401/403).
    case unauthorized

    /// Cas non catégorisé — toujours préférer un cas spécifique avant celui-ci.
    case unknown

    /// Message utilisateur prêt à afficher (i18n à brancher en V2).
    public var userMessage: String {
        switch self {
        case .network: return "Connexion impossible. Vérifie ton réseau."
        case .server(let code): return "Erreur serveur (\(code)). Réessaie dans un instant."
        case .decoding: return "Réponse inattendue du serveur."
        case .notFound: return "Élément introuvable."
        case .unauthorized: return "Session expirée. Reconnecte-toi."
        case .unknown: return "Une erreur est survenue."
        }
    }
}
