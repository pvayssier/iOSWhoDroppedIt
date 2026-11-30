import Foundation

public enum AppError: Error, Sendable, Equatable {
    case network

    case server(statusCode: Int)

    case decoding

    case notFound

    case unauthorized

    case unknown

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
