import Foundation

/// Recherche musicale via le backend (proxy multi-provider).
/// Le résultat est une track normalisée prête à être proposée au pool.
public protocol MusicSearchRepository: Sendable {
    func search(query: String, provider: MusicProvider?, limit: Int) async throws -> [Track]
}
