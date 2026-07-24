import Testing
import Foundation
@testable import DI

/// Couvre la logique de sélection d'environnement dev/prod ajoutée pour pouvoir
/// basculer le backend cloud. `.serialized` car les cas DEBUG mutent l'override
/// persisté (UserDefaults partagé).
@Suite("AppEnvironment", .serialized)
struct AppEnvironmentTests {

    @Test("dev pointe sur localhost:3000 (api + socket)")
    func devIsLocalhost() {
        #expect(AppEnvironment.dev.apiBaseURL.absoluteString == "http://localhost:3000")
        #expect(AppEnvironment.dev.socketBaseURL.absoluteString == "http://localhost:3000")
    }

    @Test("prod est une URL HTTPS distincte de dev")
    func prodIsHTTPS() {
        #expect(AppEnvironment.prod.apiBaseURL.scheme == "https")
        #expect(AppEnvironment.prod.apiBaseURL != AppEnvironment.dev.apiBaseURL)
    }

    #if DEBUG
    @Test("resolved → dev par défaut en DEBUG")
    func resolvedDefaultsToDev() {
        let original = DebugBackend.useProduction
        defer { DebugBackend.useProduction = original }

        DebugBackend.useProduction = false
        #expect(AppEnvironment.resolved.apiBaseURL == AppEnvironment.dev.apiBaseURL)
    }

    @Test("resolved → prod quand l'override debug est actif")
    func resolvedUsesProdWhenOverridden() {
        let original = DebugBackend.useProduction
        defer { DebugBackend.useProduction = original }

        DebugBackend.useProduction = true
        #expect(AppEnvironment.resolved.apiBaseURL == AppEnvironment.prod.apiBaseURL)
    }

    @Test("L'override DebugBackend est persisté")
    func debugOverridePersists() {
        let original = DebugBackend.useProduction
        defer { DebugBackend.useProduction = original }

        DebugBackend.useProduction = true
        #expect(DebugBackend.useProduction == true)
        DebugBackend.useProduction = false
        #expect(DebugBackend.useProduction == false)
    }
    #endif
}
