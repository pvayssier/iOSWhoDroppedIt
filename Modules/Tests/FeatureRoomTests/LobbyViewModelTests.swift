import Testing
import Foundation
@testable import FeatureRoom

@MainActor
@Suite("LobbyViewModel", .serialized)
struct LobbyViewModelTests {

    private func makeRoom(players: [Player], code: String = "ABC123", host: String = "h") -> Room {
        Room(code: code, hostSocketId: host, players: players, status: .lobby)
    }

    // MARK: - isHost

    @Test("En mode create, le joueur local est host")
    func isHostOnCreate() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setRoom(makeRoom(players: [Player(socketId: "s1", nickname: "Bob")]))
        mock.session.setLocalNickname("Bob")

        let vm = LobbyViewModel(action: .create(nickname: "Bob"))
        #expect(vm.isHost == true)
    }

    @Test("En mode join, host = premier joueur de la room")
    func isHostOnJoin() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setRoom(makeRoom(players: [
            Player(socketId: "s1", nickname: "Alice"),
            Player(socketId: "s2", nickname: "Bob"),
        ]))
        mock.session.setLocalNickname("Bob")

        let vm = LobbyViewModel(action: .join(code: "ABC123", nickname: "Bob"))
        #expect(vm.isHost == false)   // Bob n'est pas le premier

        mock.session.setLocalNickname("Alice")
        #expect(vm.isHost == true)
    }

    @Test("Sans room, isHost est false")
    func isHostNoRoom() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setLocalNickname("Bob")
        let vm = LobbyViewModel(action: .create(nickname: "Bob"))
        #expect(vm.isHost == false)
    }

    // MARK: - state

    @Test("state : connecting → ready → failed")
    func stateTransitions() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        let vm = LobbyViewModel(action: .create(nickname: "Bob"))

        #expect(vm.state == .connecting)

        mock.session.setRoom(makeRoom(players: [Player(socketId: "s1", nickname: "Bob")]))
        #expect(vm.state == .ready)

        mock.session.setLastError("Boom")
        #expect(vm.state == .failed(message: "Boom"))
    }

    // MARK: - roomCode fallback

    @Test("roomCode retombe sur le code de join tant que la room n'est pas ack")
    func roomCodeFallback() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        let vm = LobbyViewModel(action: .join(code: "JOIN99", nickname: "Bob"))
        #expect(vm.roomCode == "JOIN99")

        mock.session.setRoom(makeRoom(players: [], code: "REAL77"))
        #expect(vm.roomCode == "REAL77")
    }

    // MARK: - onAppear guard

    @Test("onAppear n'exécute l'action initiale qu'une fois")
    func onAppearRunsOnce() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        let vm = LobbyViewModel(action: .create(nickname: "Bob"))

        vm.onAppear()
        vm.onAppear()   // 2e appel doit être ignoré (guard)

        await waitUntil { mock.createdNicknames.count >= 1 }

        #expect(mock.connectCount == 1)
        #expect(mock.createdNicknames == ["Bob"])
    }

    @Test("onAppear en mode join émet joinRoom")
    func onAppearJoin() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        let vm = LobbyViewModel(action: .join(code: "ABC123", nickname: "Alice"))

        vm.onAppear()
        await waitUntil { mock.joined.count >= 1 }

        #expect(mock.joined.first?.code == "ABC123")
        #expect(mock.createdNicknames.isEmpty)
    }

    @Test("onAppear en mode replay n'émet ni create ni join")
    func onAppearReplay() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        let vm = LobbyViewModel(action: .replay)

        vm.onAppear()
        await waitUntil { mock.connectCount >= 1 }

        #expect(mock.createdNicknames.isEmpty)
        #expect(mock.joined.isEmpty)
    }
}
