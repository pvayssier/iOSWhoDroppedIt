import Foundation

/// Contrat de base d'un Coordinator — pierre angulaire de la navigation.
///
/// En SwiftUI, un Coordinator est typiquement une classe `@Observable` qui :
///   - détient un `NavigationPath` (ou un binding équivalent)
///   - expose des méthodes verbales (`showRoom`, `presentSettings`, etc.)
///   - décide quelle vue est rendue pour quelle Route
///
/// Cette abstraction garde les ViewModels ignorants de la navigation
/// (Single Responsibility) : un ViewModel produit des intents, le Coordinator
/// décide où on va.
///
/// `Sendable` : permet aux ViewModels actor-isolés de garder une référence
/// sûre vers leur coordinator (utile en concurrence Swift 6).
@MainActor
public protocol Coordinator: AnyObject {
    /// Type énuméré des destinations gérées par ce coordinator.
    associatedtype Route: Hashable

    /// Démarre le flow — appelé une fois par le parent.
    func start()
}

public extension Coordinator {
    func start() {
        // Implémentation par défaut volontairement vide : la plupart des
        // coordinators de feature n'ont rien à faire au démarrage.
    }
}
