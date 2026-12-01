import Testing
import Foundation
@testable import DI

@Suite("AppEnvironment", .serialized)
struct AppEnvironmentTests {

    @Test("dev points to localhost:3000 for API and socket")
    func devIsLocalhost() {
        #expect(AppEnvironment.dev.apiBaseURL.absoluteString == "http://localhost:3000")
        #expect(AppEnvironment.dev.socketBaseURL.absoluteString == "http://localhost:3000")
    }

    @Test("prod is an HTTPS URL distinct from dev")
    func prodIsHTTPS() {
        #expect(AppEnvironment.prod.apiBaseURL.scheme == "https")
        #expect(AppEnvironment.prod.apiBaseURL != AppEnvironment.dev.apiBaseURL)
    }

    #if DEBUG
    @Test("resolved defaults to dev in DEBUG")
    func resolvedDefaultsToDev() {
        let original = DebugBackend.useProduction
        defer { DebugBackend.useProduction = original }

        DebugBackend.useProduction = false
        #expect(AppEnvironment.resolved.apiBaseURL == AppEnvironment.dev.apiBaseURL)
    }

    @Test("resolved is prod when the debug override is on")
    func resolvedUsesProdWhenOverridden() {
        let original = DebugBackend.useProduction
        defer { DebugBackend.useProduction = original }

        DebugBackend.useProduction = true
        #expect(AppEnvironment.resolved.apiBaseURL == AppEnvironment.prod.apiBaseURL)
    }

    @Test("The DebugBackend override is persisted")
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
