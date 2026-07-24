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

    @Test("dropper résout le Player propriétaire du morceau")
    func dropperResolves() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seed(mock, me: "Me", votes: [:])

        let vm = RevealViewModel(roomCode: "ABC123", isHost: false)
        #expect(vm.dropper?.socketId == "sOwner")
        #expect(vm.dropper?.nickname == "Bob")
    }

    @Test("localGuessedCorrectly = true quand le vote local vise le bon owner")
    func guessedCorrect() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seed(mock, me: "Me", votes: ["sMe": "sOwner"])

        let vm = RevealViewModel(roomCode: "ABC123", isHost: false)
        #expect(vm.localGuessedCorrectly == true)
    }

    @Test("localGuessedCorrectly = false quand le vote local se trompe")
    func guessedWrong() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seed(mock, me: "Me", votes: ["sMe": "sMe"])

        let vm = RevealViewModel(roomCode: "ABC123", isHost: false)
        #expect(vm.localGuessedCorrectly == false)
    }

    @Test("localGuessedCorrectly = nil si le joueur local n'a pas voté")
    func guessedNil() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        seed(mock, me: "Me", votes: [:])

        let vm = RevealViewModel(roomCode: "ABC123", isHost: false)
        #expect(vm.localGuessedCorrectly == nil)
    }

    @Test("goNextRound : host émet nextRound, invité non")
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
}
