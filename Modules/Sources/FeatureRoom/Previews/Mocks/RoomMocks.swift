import Foundation
import FeatureRoom

/// Données de référence partagées entre tous les previews de FeatureRoom.
/// Édite ces valeurs pour expérimenter sans recompiler le main target.
public enum RoomMocks {

    // MARK: - Players

    public static let samplePlayers: [Player] = [
        Player(socketId: "host-001", nickname: "Marco"),
        Player(socketId: "p-002", nickname: "Léa"),
        Player(socketId: "p-003", nickname: "Yuki"),
        Player(socketId: "p-004", nickname: "Sam"),
        Player(socketId: "p-005", nickname: "Inès"),
        Player(socketId: "p-006", nickname: "Toi"),
    ]

    public static let twoPlayers: [Player] = Array(samplePlayers.prefix(2))
    public static let onePlayer: [Player] = Array(samplePlayers.prefix(1))

    // MARK: - Rooms

    public static func sampleRoom(
        code: String = "XK9MQ2",
        players: [Player] = samplePlayers,
        status: RoomStatus = .lobby,
        maxTracksPerPlayer: Int = 3
    ) -> Room {
        Room(
            code: code,
            hostSocketId: players.first?.socketId ?? "host-001",
            players: players,
            status: status,
            maxTracksPerPlayer: maxTracksPerPlayer
        )
    }

    /// Room avec un mix de players prêts et pas prêts pour tester la strip.
    /// `readyIndexes` = indexes des players ayant `isReady = true` (0-indexed).
    public static func sampleRoomWithReadyMap(
        readyIndexes: Set<Int>,
        players: [Player] = samplePlayers,
        code: String = "XK9MQ2",
        maxTracksPerPlayer: Int = 3
    ) -> Room {
        let augmented = players.enumerated().map { idx, player -> Player in
            player.settingReady(readyIndexes.contains(idx))
        }
        return Room(
            code: code,
            hostSocketId: augmented.first?.socketId ?? "host-001",
            players: augmented,
            status: .preparing,
            maxTracksPerPlayer: maxTracksPerPlayer
        )
    }

    // MARK: - Tracks

    // MARK: - Round reveals + scores

    public static func sampleReveal(
        ownerSocketId: String = "host-001",
        trackId: String = "deezer:sample-1"
    ) -> RoundReveal {
        RoundReveal(
            trackId: trackId,
            ownerSocketId: ownerSocketId,
            votes: [
                "p-002": ownerSocketId,    // Léa a deviné juste
                "p-003": "p-004",          // Yuki a voté Sam (wrong)
                "p-004": ownerSocketId,    // Sam a deviné juste
                "p-005": "p-002",          // Inès a voté Léa (wrong)
                "p-006": ownerSocketId,    // Toi a deviné juste
            ],
            deltas: [
                "p-002": 3,
                "p-004": 3,
                "p-006": 3,
                ownerSocketId: 2,  // 2 bluffs réussis
            ],
            scores: sampleFinalScores()
        )
    }

    public static func sampleFinalScores() -> [PlayerScore] {
        [
            PlayerScore(socketId: "p-002", nickname: "Léa", score: 18),
            PlayerScore(socketId: "p-004", nickname: "Sam", score: 15),
            PlayerScore(socketId: "p-006", nickname: "Toi", score: 12),
            PlayerScore(socketId: "p-005", nickname: "Inès", score: 11),
            PlayerScore(socketId: "host-001", nickname: "Marco", score: 9),
            PlayerScore(socketId: "p-003", nickname: "Yuki", score: 7),
        ]
    }

    public static let sampleTracks: [Track] = [
        Track(
            id: "deezer:1",
            title: "Midnight Drift",
            artist: "Æther Club",
            albumCoverURL: nil,
            previewURL: URL(string: "about:blank")!,
            durationSec: 204,
            isrc: "FRXXX2400001",
            provider: .deezer
        ),
        Track(
            id: "deezer:2",
            title: "Velvet Hours",
            artist: "Soraya Lune",
            albumCoverURL: nil,
            previewURL: URL(string: "about:blank")!,
            durationSec: 241,
            isrc: "FRXXX2400002",
            provider: .deezer
        ),
        Track(
            id: "spotify:3",
            title: "Néon Réverbère",
            artist: "Boulevard 9",
            albumCoverURL: nil,
            previewURL: URL(string: "about:blank")!,
            durationSec: 178,
            isrc: "FRXXX2400003",
            provider: .spotify
        ),
        Track(
            id: "deezer:4",
            title: "After the Drop",
            artist: "KLR & Hôtel",
            albumCoverURL: nil,
            previewURL: URL(string: "about:blank")!,
            durationSec: 227,
            isrc: "FRXXX2400004",
            provider: .deezer
        ),
    ]
}
