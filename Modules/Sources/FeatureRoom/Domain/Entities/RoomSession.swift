import Foundation
import Core

@MainActor
@Observable
public final class RoomSession {
    /// Room ack'd par le serveur. nil = "connecting" côté UI.
    public internal(set) var room: Room?

    public internal(set) var localNickname: String?

    public internal(set) var trackCount: Int = 0

    public internal(set) var lastError: String?

    public internal(set) var gameState: GameState = .lobby

    public internal(set) var currentTrack: PlayingTrackInfo?

    // MARK: - Preparation state

    /// Limite de tracks par joueur (miroir de Room.maxTracksPerPlayer, dupliqué
    /// pour rester valide même quand `room` est nil pendant les transitions).
    public internal(set) var maxTracksPerPlayer: Int = 3

    /// Tracks que MOI j'ai ajoutées à cette room. Alimenté par `room:myTracks`
    /// (sender-only) — jamais partagé avec les autres joueurs (anti-spoil).
    public internal(set) var myTracks: [Track] = []

    /// Identités (id provider + ISRC) des tracks déjà choisies dans la room,
    /// TOUS joueurs confondus. Le serveur ne dit jamais QUI a pris quoi : on
    /// s'en sert uniquement pour griser la recherche.
    public internal(set) var takenTrackKeys: Set<String> = []

    // MARK: - Round state (vote phase)

    public internal(set) var isLocalDropper: Bool = false
    public internal(set) var localVote: String?
    public internal(set) var voteCount: Int = 0
    public internal(set) var expectedVoteCount: Int = 0

    // MARK: - Reveal state

    public internal(set) var currentReveal: RoundReveal?
    public internal(set) var finalScores: [PlayerScore]?

    public init() {}

    // MARK: - Public mutators (utilisés par previews/mocks hors du module)

    public func setRoom(_ room: Room?) { self.room = room }
    public func setLocalNickname(_ nickname: String?) { self.localNickname = nickname }
    public func setTrackCount(_ count: Int) { self.trackCount = count }
    public func incrementTrackCount() { self.trackCount += 1 }
    public func decrementTrackCount() { self.trackCount = max(0, self.trackCount - 1) }
    public func setLastError(_ message: String?) { self.lastError = message }
    public func setGameState(_ state: GameState) { self.gameState = state }
    public func setCurrentTrack(_ track: PlayingTrackInfo?) { self.currentTrack = track }
    public func setIsLocalDropper(_ flag: Bool) { self.isLocalDropper = flag }
    public func setLocalVote(_ socketId: String?) { self.localVote = socketId }
    public func setVoteProgress(count: Int, expected: Int) {
        self.voteCount = count
        self.expectedVoteCount = expected
    }
    public func setCurrentReveal(_ reveal: RoundReveal?) { self.currentReveal = reveal }
    public func setFinalScores(_ scores: [PlayerScore]?) { self.finalScores = scores }
    public func setMaxTracksPerPlayer(_ max: Int) { self.maxTracksPerPlayer = max }
    public func setMyTracks(_ tracks: [Track]) { self.myTracks = tracks }

    // MARK: - Tracks déjà prises

    /// Remplace l'ensemble des identités prises (le serveur envoie un snapshot
    /// complet à chaque ajout/retrait — pas de désync possible).
    public func setTakenTrackKeys(_ keys: [String]) {
        self.takenTrackKeys = Set(keys.compactMap(Self.normalizedKey))
    }

    /// Vrai si cette musique est déjà prise par quelqu'un dans la room.
    /// On teste les deux identités : l'id provider (toujours là) et l'ISRC
    /// (absent des résultats Deezer, mais décisif en cross-provider).
    public func isTrackTaken(_ track: Track) -> Bool {
        if let id = Self.normalizedKey(track.id), takenTrackKeys.contains(id) { return true }
        if let isrc = track.isrc.flatMap(Self.normalizedKey), takenTrackKeys.contains(isrc) {
            return true
        }
        return false
    }

    /// Comparaison insensible à la casse et aux espaces ; nil pour une clé vide
    /// (sinon deux tracks sans ISRC se compareraient égales).
    static func normalizedKey(_ raw: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        return trimmed.isEmpty ? nil : trimmed
    }

    /// Met à jour le flag isReady d'un player dans la Room.
    public func setPlayerReady(socketId: String, isReady: Bool) {
        guard let current = room else { return }
        let updated = current.players.map { p -> Player in
            p.socketId == socketId ? p.settingReady(isReady) : p
        }
        room = Room(
            code: current.code,
            hostSocketId: current.hostSocketId,
            players: updated,
            status: current.status,
            maxTracksPerPlayer: current.maxTracksPerPlayer
        )
    }

    public func reset() {
        room = nil
        localNickname = nil
        trackCount = 0
        lastError = nil
        gameState = .lobby
        currentTrack = nil
        isLocalDropper = false
        localVote = nil
        voteCount = 0
        expectedVoteCount = 0
        currentReveal = nil
        finalScores = nil
        maxTracksPerPlayer = 3
        myTracks = []
        takenTrackKeys = []
    }
}

public enum GameState: String, Sendable, Equatable {
    case lobby
    /// Ajout des tracks + mark ready.
    case preparing
    case voting
    case revealing
    case ended
}
