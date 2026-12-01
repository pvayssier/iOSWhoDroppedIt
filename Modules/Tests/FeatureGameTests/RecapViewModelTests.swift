import Testing
import Foundation
import FeatureRoom
@testable import FeatureGame

@MainActor
@Suite("RecapViewModel", .serialized)
struct RecapViewModelTests {

    @Test("winner is the first of the final standings")
    func winnerIsTop() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setFinalScores([
            PlayerScore(socketId: "s1", nickname: "Bob", score: 30),
            PlayerScore(socketId: "s2", nickname: "Alice", score: 10),
        ])

        let vm = RecapViewModel(roomCode: "OLD123", isHost: true)
        #expect(vm.winner?.nickname == "Bob")
        #expect(vm.finalScores.count == 2)
    }

    @Test("hasReplayReady when the session points to a new room in the lobby")
    func hasReplayReady() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        let vm = RecapViewModel(roomCode: "OLD123", isHost: true)

        #expect(vm.hasReplayReady == false)

        mock.session.setGameState(.lobby)
        mock.session.setRoom(Room(code: "NEW999", hostSocketId: "h", players: [], status: .lobby))

        #expect(vm.hasReplayReady == true)
        #expect(vm.newReplayCode == "NEW999")
    }

    @Test("Same code as the previous room means no replay")
    func sameCodeNoReplay() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setGameState(.lobby)
        mock.session.setRoom(Room(code: "OLD123", hostSocketId: "h", players: [], status: .lobby))

        let vm = RecapViewModel(roomCode: "OLD123", isHost: true)
        #expect(vm.hasReplayReady == false)
        #expect(vm.newReplayCode == nil)
    }

    @Test("tapReplay emits requestReplay with the previous code")
    func tapReplayEmits() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        let vm = RecapViewModel(roomCode: "OLD123", isHost: true)

        await vm.tapReplay()
        #expect(mock.replayCodes == ["OLD123"])
    }

    @Test("tapHome emits leaveRoom")
    func tapHomeLeaves() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        let vm = RecapViewModel(roomCode: "OLD123", isHost: true)

        await vm.tapHome()
        #expect(mock.leaveCount == 1)
    }
}
