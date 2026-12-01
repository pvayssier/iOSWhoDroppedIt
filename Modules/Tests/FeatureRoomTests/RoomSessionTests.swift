import Testing
import Foundation
@testable import FeatureRoom

@MainActor
@Suite("RoomSession")
struct RoomSessionTests {

    private func room(players: [Player], host: String = "h") -> Room {
        Room(code: "ABC123", hostSocketId: host, players: players, status: .preparing)
    }

    @Test("setPlayerReady only changes the targeted player")
    func setPlayerReadyTargetsOne() {
        let session = RoomSession()
        session.setRoom(room(players: [
            Player(socketId: "s1", nickname: "Bob"),
            Player(socketId: "s2", nickname: "Alice"),
        ]))

        session.setPlayerReady(socketId: "s2", isReady: true)

        let players = session.room!.players
        #expect(players.first { $0.socketId == "s1" }?.isReady == false)
        #expect(players.first { $0.socketId == "s2" }?.isReady == true)
    }

    @Test("setPlayerReady without a room is a no-op")
    func setPlayerReadyNoRoom() {
        let session = RoomSession()
        session.setPlayerReady(socketId: "s1", isReady: true)
        #expect(session.room == nil)
    }

    @Test("decrementTrackCount never goes below zero")
    func trackCountFloor() {
        let session = RoomSession()
        session.setTrackCount(1)
        session.decrementTrackCount()
        session.decrementTrackCount()
        #expect(session.trackCount == 0)
    }

    @Test("incrementTrackCount increments the counter")
    func trackCountIncrement() {
        let session = RoomSession()
        session.incrementTrackCount()
        session.incrementTrackCount()
        #expect(session.trackCount == 2)
    }

    @Test("setVoteProgress sets count and expected")
    func voteProgress() {
        let session = RoomSession()
        session.setVoteProgress(count: 2, expected: 4)
        #expect(session.voteCount == 2)
        #expect(session.expectedVoteCount == 4)
    }

    @Test("reset restores the initial state")
    func resetClearsState() {
        let session = RoomSession()
        session.setRoom(room(players: [Player(socketId: "s1", nickname: "Bob")]))
        session.setLocalNickname("Bob")
        session.setTrackCount(3)
        session.setGameState(.voting)
        session.setIsLocalDropper(true)
        session.setMaxTracksPerPlayer(5)

        session.reset()

        #expect(session.room == nil)
        #expect(session.localNickname == nil)
        #expect(session.trackCount == 0)
        #expect(session.gameState == .lobby)
        #expect(session.isLocalDropper == false)
        #expect(session.maxTracksPerPlayer == 3)
        #expect(session.myTracks.isEmpty)
    }
}
