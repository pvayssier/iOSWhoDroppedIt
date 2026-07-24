import Testing
import Foundation
@testable import FeatureMusicKit

/// FeatureMusicKit encapsule MusicKit (SDK + autorisation device, non testable
/// unitairement). Le seul métier pur exposé est le modèle `AppleMusicTrack` et
/// le contrat `AppleMusicSearchService` — c'est ce qu'on couvre ici.
@Suite("AppleMusicTrack / service")
struct AppleMusicTrackTests {

    private func track(id: String, isrc: String = "ISRC1") -> AppleMusicTrack {
        AppleMusicTrack(
            id: id, isrc: isrc, title: "One More Time", artist: "Daft Punk",
            albumCoverURL: URL(string: "https://cdn/c.jpg"),
            previewURL: URL(string: "https://cdn/p.m4a"),
            durationSec: 30
        )
    }

    @Test("Égalité valeur + identité par id")
    func equalityAndIdentity() {
        #expect(track(id: "t1") == track(id: "t1"))
        #expect(track(id: "t1") != track(id: "t2"))
        #expect(track(id: "t1").id == "t1")
    }

    @Test("Le contrat AppleMusicSearchService est mockable (seam de test)")
    func serviceIsMockable() async throws {
        let service = StubAppleMusicSearchService(results: [track(id: "t1"), track(id: "t2")])
        let out = try await service.search(query: "daft", limit: 20)
        #expect(out.count == 2)
        #expect(service.lastQuery == "daft")
    }
}

private final class StubAppleMusicSearchService: AppleMusicSearchService, @unchecked Sendable {
    let results: [AppleMusicTrack]
    private(set) var lastQuery: String?
    init(results: [AppleMusicTrack]) { self.results = results }
    func search(query: String, limit: Int) async throws -> [AppleMusicTrack] {
        lastQuery = query
        return results
    }
}
