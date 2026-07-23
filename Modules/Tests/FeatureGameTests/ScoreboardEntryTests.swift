import Testing
import Foundation
@testable import FeatureGame

@Suite("ScoreboardEntry")
struct ScoreboardEntryTests {

    private func entry(rank: Int, name: String) -> ScoreboardEntry {
        ScoreboardEntry(rank: rank, socketId: "s\(rank)", name: name, score: 0, delta: 0, isYou: false)
    }

    @Test("initials = première lettre en majuscule")
    func initials() {
        #expect(entry(rank: 1, name: "bob").initials == "B")
        #expect(entry(rank: 2, name: "Alice").initials == "A")
    }

    @Test("hue déterministe basé sur le rang")
    func hue() {
        #expect(entry(rank: 0, name: "x").hue == 0)
        #expect(entry(rank: 1, name: "x").hue == 67)
        #expect(entry(rank: 6, name: "x").hue == Double((6 * 67) % 360)) // 42
    }

    @Test("id == socketId")
    func identity() {
        #expect(entry(rank: 3, name: "x").id == "s3")
    }
}
