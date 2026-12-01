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

    @Test("In create mode, the local player is the host")
    func isHostOnCreate() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setRoom(makeRoom(players: [Player(socketId: "s1", nickname: "Bob")]))
        mock.session.setLocalNickname("Bob")

        let vm = LobbyViewModel(action: .create(nickname: "Bob"))
        #expect(vm.isHost == true)
    }

    @Test("In join mode, the host is the first player of the room")
    func isHostOnJoin() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        mock.session.setRoom(makeRoom(players: [
            Player(socketId: "s1", nickname: "Alice"),
            Player(socketId: "s2", nickname: "Bob"),
        ]))
        mock.session.setLocalNickname("Bob")

        let vm = LobbyViewModel(action: .join(code: "ABC123", nickname: "Bob"))
        #expect(vm.isHost == false)

        mock.session.setLocalNickname("Alice")
        #expect(vm.isHost == true)
    }

    @Test("Without a room, isHost is false")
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

    @Test("roomCode falls back to the join code until the room is acknowledged")
    func roomCodeFallback() {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        let vm = LobbyViewModel(action: .join(code: "JOIN99", nickname: "Bob"))
        #expect(vm.roomCode == "JOIN99")

        mock.session.setRoom(makeRoom(players: [], code: "REAL77"))
        #expect(vm.roomCode == "REAL77")
    }

    // MARK: - onAppear guard

    @Test("onAppear runs the initial action only once")
    func onAppearRunsOnce() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        let vm = LobbyViewModel(action: .create(nickname: "Bob"))

        vm.onAppear()
        vm.onAppear()

        await waitUntil { mock.createdNicknames.count >= 1 }

        #expect(mock.connectCount == 1)
        #expect(mock.createdNicknames == ["Bob"])
    }

    @Test("onAppear in join mode emits joinRoom")
    func onAppearJoin() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        let vm = LobbyViewModel(action: .join(code: "ABC123", nickname: "Alice"))

        vm.onAppear()
        await waitUntil { mock.joined.count >= 1 }

        #expect(mock.joined.first?.code == "ABC123")
        #expect(mock.createdNicknames.isEmpty)
    }

    @Test("onAppear in replay mode emits neither create nor join")
    func onAppearReplay() async {
        let mock = TestContainer.registerRoom(MockRoomRepository())
        let vm = LobbyViewModel(action: .replay)

        vm.onAppear()
        await waitUntil { mock.connectCount >= 1 }

        #expect(mock.createdNicknames.isEmpty)
        #expect(mock.joined.isEmpty)
    }
}
