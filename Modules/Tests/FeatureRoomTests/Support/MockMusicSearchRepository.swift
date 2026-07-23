import Foundation
@testable import FeatureRoom

/// Mock du `MusicSearchRepository` — renvoie des résultats stubés et note la
/// dernière requête. `@unchecked Sendable` : la mutation reste sur le MainActor
/// (appelée par les VMs isolés MainActor).
final class MockMusicSearchRepository: MusicSearchRepository, @unchecked Sendable {
    var stubbedResults: [Track] = []
    var errorToThrow: Error?
    private(set) var lastQuery: String?
    private(set) var callCount = 0

    func search(query: String, provider: MusicProvider?, limit: Int) async throws -> [Track] {
        callCount += 1
        lastQuery = query
        if let error = errorToThrow { throw error }
        return stubbedResults
    }
}
