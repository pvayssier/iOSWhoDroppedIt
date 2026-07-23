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

    /// Environnement par défaut (dev local — backend NestJS sur localhost:3000).
    public static let dev = AppEnvironment(
        apiBaseURL: URL(string: "http://localhost:3000")!,
        socketBaseURL: URL(string: "http://localhost:3000")!
    )
}
