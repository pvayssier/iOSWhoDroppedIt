import Foundation
@testable import FeatureRoom

/// Mock du `RoomRepository` — enregistre les appels et expose une `RoomSession`
/// mutable pour piloter les propriétés dérivées des ViewModels.
@MainActor
final class MockRoomRepository: RoomRepository {
    let session = RoomSession()

    // Compteurs / enregistrements
    private(set) var connectCount = 0
    private(set) var disconnectCount = 0
    private(set) var createdNicknames: [String] = []
    private(set) var joined: [(code: String, nickname: String)] = []
    private(set) var leaveCount = 0
    private(set) var setMaxTracksCalls: [(code: String, max: Int)] = []
    private(set) var startPreparationCodes: [String] = []
    private(set) var addedTracks: [(payload: TrackIngestionPayload, code: String)] = []
    private(set) var removedTracks: [(code: String, trackId: String)] = []
    private(set) var setReadyCalls: [(code: String, isReady: Bool)] = []
    private(set) var startGameCodes: [String] = []
    private(set) var voteCalls: [(code: String, forSocketId: String)] = []
    private(set) var nextRoundCodes: [String] = []
    private(set) var replayCodes: [String] = []

    /// Si défini, toutes les méthodes `throws` lèvent cette erreur.
    var errorToThrow: Error?

    private func throwIfNeeded() throws {
        if let error = errorToThrow { throw error }
    }

    func connect() async { connectCount += 1 }
    func disconnect() { disconnectCount += 1 }

    func createRoom(nickname: String) async throws {
        try throwIfNeeded()
        createdNicknames.append(nickname)
    }

    func joinRoom(code: String, nickname: String) async throws {
        try throwIfNeeded()
        joined.append((code, nickname))
    }

    func leaveRoom() async throws {
        try throwIfNeeded()
        leaveCount += 1
    }

    func setMaxTracks(code: String, max: Int) async throws {
        try throwIfNeeded()
        setMaxTracksCalls.append((code, max))
    }

    func startPreparation(code: String) async throws {
        try throwIfNeeded()
        startPreparationCodes.append(code)
    }

    func addTrack(_ track: TrackIngestionPayload, code: String) async throws {
        try throwIfNeeded()
        addedTracks.append((track, code))
    }

    func removeTrack(code: String, trackId: String) async throws {
        try throwIfNeeded()
        removedTracks.append((code, trackId))
    }

    func setReady(code: String, isReady: Bool) async throws {
        try throwIfNeeded()
        setReadyCalls.append((code, isReady))
    }

    func startGame(code: String) async throws {
        try throwIfNeeded()
        startGameCodes.append(code)
    }

    func vote(code: String, forSocketId: String) async throws {
        try throwIfNeeded()
        voteCalls.append((code, forSocketId))
    }

    func nextRound(code: String) async throws {
        try throwIfNeeded()
        nextRoundCodes.append(code)
    }

    func requestReplay(oldCode: String) async throws {
        try throwIfNeeded()
        replayCodes.append(oldCode)
    }
}
