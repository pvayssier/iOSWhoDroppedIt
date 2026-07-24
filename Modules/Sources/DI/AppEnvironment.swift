import Foundation

/// Environnement d'exécution — URLs back, flags features, etc.
///
/// Volontairement passé EN PARAMÈTRE de bootstrap (cf. Container+App.swift),
/// pas lu depuis le bundle ou Info.plist : tests et previews peuvent injecter
/// leur propre environnement sans toucher au .plist.
public struct AppEnvironment: Sendable {
    public let apiBaseURL: URL
    public let socketBaseURL: URL

    public init(apiBaseURL: URL, socketBaseURL: URL) {
        self.apiBaseURL = apiBaseURL
        self.socketBaseURL = socketBaseURL
    }

    /// Environnement dev local — backend NestJS sur localhost:3000.
    public static let dev = AppEnvironment(
        apiBaseURL: URL(string: "http://localhost:3000")!,
        socketBaseURL: URL(string: "http://localhost:3000")!
    )

    /// Environnement de production — backend cloud.
    /// ⚠️ Remplace l'URL ci-dessous par ta vraie URL de prod.
    public static let prod = AppEnvironment(
        apiBaseURL: URL(string: "https://api.whodroppedit.app")!,
        socketBaseURL: URL(string: "https://api.whodroppedit.app")!
    )

    /// Environnement résolu au démarrage (appelé par le bootstrap DI).
    ///
    /// - **Release** : toujours `.prod` — impossible de partir sur localhost par
    ///   accident (TestFlight/App Store).
    /// - **Debug** : `.dev` par défaut, ou `.prod` si l'override manuel est activé
    ///   via le toggle de la sheet profil (cf. `DebugBackend`).
    public static var resolved: AppEnvironment {
        #if DEBUG
        return DebugBackend.useProduction ? .prod : .dev
        #else
        return .prod
        #endif
    }
}

#if DEBUG
/// Override manuel de l'environnement backend — **DEBUG uniquement**.
///
/// Persisté dans `UserDefaults` : l'env étant figé au bootstrap (singleton
/// Factory), basculer le flag prend effet **au prochain lancement** de l'app.
/// Ce type n'est pas compilé en Release, aucun risque de fuite en prod.
public enum DebugBackend {
    private static let key = "debug.useProductionBackend"

    /// `true` → un build debug tape sur la prod ; `false` → localhost (défaut).
    public static var useProduction: Bool {
        get { UserDefaults.standard.bool(forKey: key) }
        set { UserDefaults.standard.set(newValue, forKey: key) }
    }
}
#endif
