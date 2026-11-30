import Foundation

struct ScoreboardEntry: Identifiable, Sendable {
    let rank: Int
    let socketId: String
    let name: String
    let score: Int
    let delta: Int
    let isYou: Bool
    var id: String { socketId }

    var hue: Double { Double((rank * 67) % 360) }
    var initials: String { String(name.prefix(1)).uppercased() }
}
