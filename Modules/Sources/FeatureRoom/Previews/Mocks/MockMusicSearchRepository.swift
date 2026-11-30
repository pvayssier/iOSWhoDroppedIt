import Foundation
import FeatureRoom

public final class MockMusicSearchRepository: MusicSearchRepository {

    private let delay: Duration
    private let resultsOverride: [Track]?

    public init(delay: Duration = .milliseconds(150), results: [Track]? = nil) {
        self.delay = delay
        self.resultsOverride = results
    }

    public func search(query: String, provider: MusicProvider?, limit: Int) async throws -> [Track] {
        try? await Task.sleep(for: delay)
        let pool = resultsOverride ?? RoomMocks.sampleTracks
        let q = query.lowercased()
        return pool.filter {
            q.isEmpty || $0.title.lowercased().contains(q) || $0.artist.lowercased().contains(q)
        }
    }
}
