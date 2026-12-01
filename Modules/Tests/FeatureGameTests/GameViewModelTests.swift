import Testing
import Foundation
import Core
import FeatureRoom
@testable import FeatureGame

@MainActor
@Suite("GameViewModel", .serialized)
struct GameViewModelTests {

    private func seedRoom(_ mock: MockRoomRepository, me: String) {
        mock.session.setLocalNickname(me)
        mock.session.setRoom(Room(code: "ABC123", hostSocketId: "h", players: [
            Player(socketId: "s1", nickname: "Bob"),
            Player(socketId: "s2", nickname: "Alice"),
            Player(socketId: "sMe", nickname: me),
        ], status: .playing))
    }

    // MARK: - votableTargets

    @Test("votableTargets excludes the local player")
    func votableExcludesSelf() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seedRoom(mock, me: "Me")

        let vm = GameViewModel(roomCode: "ABC123", isHost: false)
        let names = vm.votableTargets.map(\.nickname)

        #expect(names.contains("Me") == false)
        #expect(Set(names) == ["Bob", "Alice"])
    }

    @Test("Without a local nickname, votableTargets returns every player")
    func votableFallback() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setRoom(Room(code: "ABC123", hostSocketId: "h", players: [
            Player(socketId: "s1", nickname: "Bob"),
        ], status: .playing))

        let vm = GameViewModel(roomCode: "ABC123", isHost: false)
        #expect(vm.votableTargets.count == 1)
    }

    // MARK: - session reads

    @Test("Vote counters mirror the session")
    func voteProgressReads() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setVoteProgress(count: 2, expected: 3)
        mock.session.setIsLocalDropper(true)

        let vm = GameViewModel(roomCode: "ABC123", isHost: false)
        #expect(vm.voteCount == 2)
        #expect(vm.expectedVotes == 3)
        #expect(vm.isDropper == true)
    }

    // MARK: - vote()

    @Test("vote sends the vote to the repository")
    func voteEmits() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seedRoom(mock, me: "Me")

        let vm = GameViewModel(roomCode: "ABC123", isHost: false)
        vm.vote(for: "s1")

        await waitUntil { !mock.voteCalls.isEmpty }
        #expect(mock.voteCalls.first?.forSocketId == "s1")
        #expect(mock.voteCalls.first?.code == "ABC123")
    }

    @Test("The dropper cannot vote")
    func dropperCannotVote() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seedRoom(mock, me: "Me")
        mock.session.setIsLocalDropper(true)

        let vm = GameViewModel(roomCode: "ABC123", isHost: false)
        vm.vote(for: "s1")

        await Task.yield()
        #expect(mock.voteCalls.isEmpty)
    }

    @Test("Voting twice for the same player is ignored")
    func sameVoteIgnored() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seedRoom(mock, me: "Me")
        mock.session.setLocalVote("s1")

        let vm = GameViewModel(roomCode: "ABC123", isHost: false)
        vm.vote(for: "s1")

        await Task.yield()
        #expect(mock.voteCalls.isEmpty)
    }

    // MARK: - leaveRoom

    @Test("leaveRoom asks the server to leave the room")
    func leaveRoomLeaves() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seedRoom(mock, me: "Me")
        let vm = GameViewModel(roomCode: "ABC123", isHost: false)

        await vm.leaveRoom()

        #expect(mock.leaveCount == 1)
    }

    @Test("leaveRoom swallows server errors so the player can always quit")
    func leaveRoomIgnoresErrors() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.errorToThrow = URLError(.notConnectedToInternet)
        let vm = GameViewModel(roomCode: "ABC123", isHost: false)

        await vm.leaveRoom()

        #expect(mock.leaveCount == 0)
    }
}
