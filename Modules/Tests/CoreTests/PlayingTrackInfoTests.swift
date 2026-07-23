import Testing
import Foundation
@testable import Core

@Suite("PlayingTrackInfo")
struct PlayingTrackInfoTests {

    private func make(id: String, title: String = "Around the World") -> PlayingTrackInfo {
        PlayingTrackInfo(
            trackId: id,
            title: title,
            artist: "Daft Punk",
            albumCoverURL: URL(string: "https://cdn.test/cover.jpg"),
            previewURL: URL(string: "https://cdn.test/preview.m4a")!
        )
    }

    @Test("Deux tracks identiques sont égales et partagent leur hash")
    func equalityAndHash() {
        let a = make(id: "t1")
        let b = make(id: "t1")
        #expect(a == b)
        #expect(a.hashValue == b.hashValue)
    }

    @Test("Le trackId discrimine l'identité")
    func inequalityOnId() {
        #expect(make(id: "t1") != make(id: "t2"))
    }

    @Test("Un cover nil reste distinct d'un cover renseigné")
    func coverOptionality() {
        let withCover = make(id: "t1")
        let withoutCover = PlayingTrackInfo(
            trackId: "t1",
            title: "Around the World",
            artist: "Daft Punk",
            albumCoverURL: nil,
            previewURL: URL(string: "https://cdn.test/preview.m4a")!
        )
        #expect(withCover != withoutCover)
    }
}
