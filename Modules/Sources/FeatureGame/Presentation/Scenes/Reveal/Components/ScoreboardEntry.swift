import Foundation

/// Data row du scoreboard de Reveal — combine PlayerScore (état serveur)
/// + delta du round courant + flag "vous".
struct ScoreboardEntry: Identifiable, Sendable {
    let rank: Int
    let socketId: String
    let name: String
    let score: Int
    let delta: Int
    let isYou: Bool
    var id: String { socketId }

    /// Hue déterministe basé sur l'index pour la palette de l'avatar.
    var hue: Double { Double((rank * 67) % 360) }
    var initials: String { String(name.prefix(1)).uppercased() }
}
