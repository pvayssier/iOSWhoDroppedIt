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

    @Test("Identical tracks are equal and share their hash")
    func equalityAndHash() {
        let first = make(id: "t1")
        let second = make(id: "t1")
        #expect(first == second)
        #expect(first.hashValue == second.hashValue)
    }

    @Test("trackId drives identity")
    func inequalityOnId() {
        #expect(make(id: "t1") != make(id: "t2"))
    }

    @Test("A nil cover differs from a set cover")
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
