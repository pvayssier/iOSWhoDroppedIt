import Foundation

public protocol MusicSearchRepository: Sendable {
    func search(query: String, provider: MusicProvider?, limit: Int) async throws -> [Track]
}
