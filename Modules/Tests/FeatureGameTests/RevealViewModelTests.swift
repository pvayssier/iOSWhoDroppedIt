import Testing
import Foundation
import FeatureRoom
@testable import FeatureGame

@MainActor
@Suite("RevealViewModel", .serialized)
struct RevealViewModelTests {

    private func seed(_ mock: MockRoomRepository, me: String, votes: [String: String]) {
        mock.session.setLocalNickname(me)
        mock.session.setRoom(Room(code: "ABC123", hostSocketId: "h", players: [
            Player(socketId: "sOwner", nickname: "Bob"),
            Player(socketId: "sMe", nickname: me),
        ], status: .playing))
        mock.session.setCurrentReveal(RoundReveal(
            trackId: "t1",
            ownerSocketId: "sOwner",
            votes: votes,
            deltas: [:],
            scores: []
        ))
    }

    @Test("dropper resolves the player who owns the track")
    func dropperResolves() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seed(mock, me: "Me", votes: [:])

        let vm = RevealViewModel(roomCode: "ABC123", isHost: false)
        #expect(vm.dropper?.socketId == "sOwner")
        #expect(vm.dropper?.nickname == "Bob")
    }

    @Test("localGuessedCorrectly is true when the local vote targets the owner")
    func guessedCorrect() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seed(mock, me: "Me", votes: ["sMe": "sOwner"])

        let vm = RevealViewModel(roomCode: "ABC123", isHost: false)
        #expect(vm.localGuessedCorrectly == true)
    }

    @Test("localGuessedCorrectly is false when the local vote is wrong")
    func guessedWrong() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seed(mock, me: "Me", votes: ["sMe": "sMe"])

        let vm = RevealViewModel(roomCode: "ABC123", isHost: false)
        #expect(vm.localGuessedCorrectly == false)
    }

    @Test("localGuessedCorrectly is nil when the local player did not vote")
    func guessedNil() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seed(mock, me: "Me", votes: [:])

        let vm = RevealViewModel(roomCode: "ABC123", isHost: false)
        #expect(vm.localGuessedCorrectly == nil)
    }

    @Test("goNextRound emits nextRound for the host only")
    func goNextRoundHostOnly() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seed(mock, me: "Me", votes: [:])

        let guest = RevealViewModel(roomCode: "ABC123", isHost: false)
        await guest.goNextRound()
        #expect(mock.nextRoundCodes.isEmpty)

        let host = RevealViewModel(roomCode: "ABC123", isHost: true)
        await host.goNextRound()
        #expect(mock.nextRoundCodes == ["ABC123"])
    }

    // MARK: - Derived data

    private func seedFullReveal(_ mock: MockRoomRepository, myVote: String?) {
        mock.session.setLocalNickname("Me")
        mock.session.setRoom(Room(code: "ABC123", hostSocketId: "h", players: [
            Player(socketId: "sOwner", nickname: "Bob"),
            Player(socketId: "sAlice", nickname: "Alice"),
            Player(socketId: "sMe", nickname: "Me"),
        ], status: .playing))
        mock.session.setCurrentReveal(RoundReveal(
            trackId: "t1",
            ownerSocketId: "sOwner",
            votes: myVote.map { ["sMe": $0] } ?? [:],
            deltas: ["sMe": 100, "sOwner": 50],
            scores: [
                PlayerScore(socketId: "sMe", nickname: "Me", score: 300),
                PlayerScore(socketId: "sOwner", nickname: "Bob", score: 250),
                PlayerScore(socketId: "sAlice", nickname: "Alice", score: 0),
            ]
        ))
    }

    @Test("revealedPlayers flags the dropper and keeps the room order")
    func revealedPlayersFlagsDropper() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seedFullReveal(mock, myVote: "sOwner")

        let players = RevealViewModel(roomCode: "ABC123", isHost: false).revealedPlayers

        #expect(players.map(\.player.socketId) == ["sOwner", "sAlice", "sMe"])
        #expect(players.map(\.index) == [0, 1, 2])
        #expect(players.filter(\.isDropper).map(\.player.socketId) == ["sOwner"])
        #expect(players.allSatisfy { !$0.wasWronglyAccused })
    }

    @Test("revealedPlayers marks the player the local user wrongly accused")
    func revealedPlayersMarksWrongVote() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seedFullReveal(mock, myVote: "sAlice")

        let players = RevealViewModel(roomCode: "ABC123", isHost: false).revealedPlayers

        #expect(players.filter(\.wasWronglyAccused).map(\.player.socketId) == ["sAlice"])
    }

    @Test("revealedPlayers is empty before the reveal arrives")
    func revealedPlayersEmptyWithoutReveal() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setRoom(Room(code: "ABC123", hostSocketId: "h", players: [
            Player(socketId: "s1", nickname: "Bob"),
        ], status: .playing))

        #expect(RevealViewModel(roomCode: "ABC123", isHost: false).revealedPlayers.isEmpty)
    }

    @Test("scoreboardEntries ranks scores with deltas and flags the local player")
    func scoreboardEntries() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seedFullReveal(mock, myVote: nil)

        let entries = RevealViewModel(roomCode: "ABC123", isHost: false).scoreboardEntries

        #expect(entries.map(\.rank) == [1, 2, 3])
        #expect(entries.map(\.name) == ["Me", "Bob", "Alice"])
        #expect(entries.map(\.delta) == [100, 50, 0])
        #expect(entries.map(\.isYou) == [true, false, false])
    }

    @Test("pointsDelta defaults to zero for a player without points")
    func pointsDeltaDefault() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seedFullReveal(mock, myVote: nil)
        let vm = RevealViewModel(roomCode: "ABC123", isHost: false)

        #expect(vm.pointsDelta(for: Player(socketId: "sOwner", nickname: "Bob")) == 50)
        #expect(vm.pointsDelta(for: Player(socketId: "sAlice", nickname: "Alice")) == 0)
    }
}
