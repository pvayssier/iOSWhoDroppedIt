import Foundation
import Factory
import FeatureRoom
@testable import FeatureGame

/// Mock du `RoomRepository` (défini dans FeatureRoom) pour piloter les VMs de jeu.
@MainActor
final class MockRoomRepository: RoomRepository {
    let session = RoomSession()

    private(set) var connectCount = 0
    private(set) var voteCalls: [(code: String, forSocketId: String)] = []
    private(set) var nextRoundCodes: [String] = []
    private(set) var leaveCount = 0
    private(set) var replayCodes: [String] = []

    var errorToThrow: Error?
    private func throwIfNeeded() throws { if let e = errorToThrow { throw e } }

    func connect() async { connectCount += 1 }
    func disconnect() {}
    func createRoom(nickname: String) async throws { try throwIfNeeded() }
    func joinRoom(code: String, nickname: String) async throws { try throwIfNeeded() }
    func leaveRoom() async throws { try throwIfNeeded(); leaveCount += 1 }
    func setMaxTracks(code: String, max: Int) async throws { try throwIfNeeded() }
    func startPreparation(code: String) async throws { try throwIfNeeded() }
    func addTrack(_ track: TrackIngestionPayload, code: String) async throws { try throwIfNeeded() }
    func removeTrack(code: String, trackId: String) async throws { try throwIfNeeded() }
    func setReady(code: String, isReady: Bool) async throws { try throwIfNeeded() }
    func startGame(code: String) async throws { try throwIfNeeded() }
    func vote(code: String, forSocketId: String) async throws {
        try throwIfNeeded()
        voteCalls.append((code, forSocketId))
    }
    func nextRound(code: String) async throws { try throwIfNeeded(); nextRoundCodes.append(code) }
    func requestReplay(oldCode: String) async throws { try throwIfNeeded(); replayCodes.append(oldCode) }
}

@MainActor
enum TestContainer {
    @discardableResult
    static func registerRoom(_ mock: MockRoomRepository) -> MockRoomRepository {
        Container.shared.roomRepository.register { mock }
        return mock
    }
}

@MainActor
func waitUntil(timeout: Duration = .seconds(2), _ condition: () -> Bool) async {
    let start = ContinuousClock.now
    while !condition() {
        if ContinuousClock.now - start > timeout { return }
        try? await Task.sleep(for: .milliseconds(10))
    }
}
