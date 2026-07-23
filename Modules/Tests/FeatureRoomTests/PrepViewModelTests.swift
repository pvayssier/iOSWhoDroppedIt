import Testing
import Foundation
@testable import FeatureRoom

@MainActor
@Suite("PrepViewModel", .serialized)
struct PrepViewModelTests {

    private func track(_ id: String) -> Track {
        Track(
            id: id, title: "t\(id)", artist: "a",
            albumCoverURL: nil, previewURL: URL(string: "https://cdn/\(id).m4a")!,
            durationSec: 30, isrc: nil, provider: .deezer
        )
    }

    // MARK: - slots

    @Test("slots = tracks remplis + slots vides pour compléter maxTracks")
    func slotsPadding() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setMaxTracksPerPlayer(3)
        mock.session.setMyTracks([track("1"), track("2")])

        let vm = PrepViewModel(roomCode: "ABC123", isHost: false)
        let slots = vm.slots

        #expect(slots.count == 3)
        #expect(slots[0] == .filled(track("1")))
        #expect(slots[1] == .filled(track("2")))
        #expect(slots[2] == .empty(index: 2))
    }

    @Test("canReady seulement quand le quota de tracks est atteint")
    func canReadyThreshold() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setMaxTracksPerPlayer(2)

        let vm = PrepViewModel(roomCode: "ABC123", isHost: false)

        mock.session.setMyTracks([track("1")])
        #expect(vm.canReady == false)

        mock.session.setMyTracks([track("1"), track("2")])
        #expect(vm.canReady == true)
    }

    // MARK: - ready counters

    @Test("readyPlayersCount compte les joueurs prêts")
    func readyPlayersCount() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setRoom(Room(code: "ABC123", hostSocketId: "h", players: [
            Player(socketId: "h", nickname: "Host", isReady: false),
            Player(socketId: "s1", nickname: "Bob", isReady: true),
            Player(socketId: "s2", nickname: "Alice", isReady: true),
        ], status: .preparing))

        let vm = PrepViewModel(roomCode: "ABC123", isHost: true)
        #expect(vm.readyPlayersCount == 2)
        #expect(vm.totalPlayers == 3)
    }

    @Test("allNonHostReady : tous les non-hosts prêts")
    func allNonHostReady() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        let host = "h"

        // Un non-host non prêt → false
        mock.session.setRoom(Room(code: "ABC123", hostSocketId: host, players: [
            Player(socketId: host, nickname: "Host", isReady: false),
            Player(socketId: "s1", nickname: "Bob", isReady: true),
            Player(socketId: "s2", nickname: "Alice", isReady: false),
        ], status: .preparing))
        let vm = PrepViewModel(roomCode: "ABC123", isHost: true)
        #expect(vm.allNonHostReady == false)

        // Tous les non-hosts prêts → true
        mock.session.setPlayerReady(socketId: "s2", isReady: true)
        #expect(vm.allNonHostReady == true)
    }

    @Test("allNonHostReady est false s'il n'y a que le host")
    func allNonHostReadyHostOnly() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setRoom(Room(code: "ABC123", hostSocketId: "h", players: [
            Player(socketId: "h", nickname: "Host"),
        ], status: .preparing))
        let vm = PrepViewModel(roomCode: "ABC123", isHost: true)
        #expect(vm.allNonHostReady == false)
    }

    // MARK: - local ready

    @Test("isLocalReady résolu via le pseudo local")
    func isLocalReady() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setLocalNickname("Bob")
        mock.session.setRoom(Room(code: "ABC123", hostSocketId: "h", players: [
            Player(socketId: "s1", nickname: "Bob", isReady: true),
        ], status: .preparing))

        let vm = PrepViewModel(roomCode: "ABC123", isHost: false)
        #expect(vm.isLocalReady == true)
    }

    // MARK: - actions

    @Test("toggleReady (non-host, quota atteint) émet setReady inversé")
    func toggleReadyEmits() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setMaxTracksPerPlayer(1)
        mock.session.setMyTracks([track("1")])
        mock.session.setLocalNickname("Bob")
        mock.session.setRoom(Room(code: "ABC123", hostSocketId: "h", players: [
            Player(socketId: "s1", nickname: "Bob", isReady: false),
        ], status: .preparing))

        let vm = PrepViewModel(roomCode: "ABC123", isHost: false)
        await vm.toggleReady()

        #expect(mock.setReadyCalls.count == 1)
        #expect(mock.setReadyCalls.first?.isReady == true)  // inverse de false
    }

    @Test("startGameTapped bloqué tant que les non-hosts ne sont pas prêts")
    func startGameGuard() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setRoom(Room(code: "ABC123", hostSocketId: "h", players: [
            Player(socketId: "h", nickname: "Host"),
            Player(socketId: "s1", nickname: "Bob", isReady: false),
        ], status: .preparing))

        let vm = PrepViewModel(roomCode: "ABC123", isHost: true)
        await vm.startGameTapped()
        #expect(mock.startGameCodes.isEmpty)

        mock.session.setPlayerReady(socketId: "s1", isReady: true)
        await vm.startGameTapped()
        #expect(mock.startGameCodes == ["ABC123"])
    }
}
