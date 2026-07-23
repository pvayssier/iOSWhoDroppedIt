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

    @Test("votableTargets exclut le joueur local")
    func votableExcludesSelf() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seedRoom(mock, me: "Me")

        let vm = GameViewModel(roomCode: "ABC123", isHost: false)
        let names = vm.votableTargets.map(\.nickname)

        #expect(names.contains("Me") == false)
        #expect(Set(names) == ["Bob", "Alice"])
    }

    @Test("Sans pseudo local, votableTargets renvoie tous les joueurs")
    func votableFallback() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setRoom(Room(code: "ABC123", hostSocketId: "h", players: [
            Player(socketId: "s1", nickname: "Bob"),
        ], status: .playing))

        let vm = GameViewModel(roomCode: "ABC123", isHost: false)
        #expect(vm.votableTargets.count == 1)
    }

    // MARK: - session reads

    @Test("Les compteurs de vote reflètent la session")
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

    @Test("vote émet le vote vers le repository")
    func voteEmits() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seedRoom(mock, me: "Me")

        let vm = GameViewModel(roomCode: "ABC123", isHost: false)
        vm.vote(for: "s1")

        await waitUntil { !mock.voteCalls.isEmpty }
        #expect(mock.voteCalls.first?.forSocketId == "s1")
        #expect(mock.voteCalls.first?.code == "ABC123")
    }

    @Test("Le dropper ne peut pas voter")
    func dropperCannotVote() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seedRoom(mock, me: "Me")
        mock.session.setIsLocalDropper(true)

        let vm = GameViewModel(roomCode: "ABC123", isHost: false)
        vm.vote(for: "s1")

        await Task.yield()
        #expect(mock.voteCalls.isEmpty)
    }

    @Test("Re-voter la même cible est ignoré")
    func sameVoteIgnored() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seedRoom(mock, me: "Me")
        mock.session.setLocalVote("s1")

        let vm = GameViewModel(roomCode: "ABC123", isHost: false)
        vm.vote(for: "s1")

        await Task.yield()
        #expect(mock.voteCalls.isEmpty)
    }
}
