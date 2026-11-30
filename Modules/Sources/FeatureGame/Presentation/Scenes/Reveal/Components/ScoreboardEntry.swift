import Foundation

public struct ScoreboardEntry: Identifiable, Equatable, Sendable {
    public let rank: Int
    public let socketId: String
    public let name: String
    public let score: Int
    public let delta: Int
    public let isYou: Bool
    public var id: String { socketId }

    public var hue: Double { Double((rank * 67) % 360) }
    public var initials: String { String(name.prefix(1)).uppercased() }
}
