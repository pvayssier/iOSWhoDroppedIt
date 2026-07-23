import Foundation
import Factory
import Networking

/// Enregistrement des dépendances Networking dans le container Factory.
///
/// Pattern : chaque "couche" étend `Container` avec ses dépendances dans son
/// propre fichier. L'app au démarrage appelle `Container.shared.bootstrap(env:)`
/// pour figer l'environnement.
///
/// Scope `.singleton` : un seul client HTTP/Socket pour toute l'app — évite
/// les sessions/connexions multiples qui ouvriraient plusieurs sockets.
public extension Container {
    var httpClient: Factory<HTTPClient> {
        self {
            let env = self.appEnvironment()
            return URLSessionHTTPClient(baseURL: env.apiBaseURL)
        }
        .singleton
    }

    var socketClient: Factory<SocketClient> {
        self {
            let env = self.appEnvironment()
            return LiveSocketClient(baseURL: env.socketBaseURL, log: false)
        }
        .singleton
    }

    /// Placeholder remplacé par bootstrap(env:) au démarrage de l'app.
    /// Force un crash explicite si on tente d'utiliser le container avant init.
    ///
    /// `internal` (par défaut) plutôt que fileprivate : permet à bootstrap(env:)
    /// défini plus bas de l'appeler (même module = visible).
    internal var appEnvironment: Factory<AppEnvironment> {
        self { fatalError("AppEnvironment not bootstrapped — call Container.shared.bootstrap(env:) in @main") }
            .singleton
    }
}

public extension Container {
    /// Point d'entrée appelé une seule fois au démarrage de l'app
    /// (cf. iOSWhoDroppedItApp.init()).
    func bootstrap(env: AppEnvironment) {
        appEnvironment.register { env }
    }
}
