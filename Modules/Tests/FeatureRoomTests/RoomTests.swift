import Testing
@testable import FeatureRoom

@Suite("Room")
struct RoomTests {

    private let room = Room(
        code: "ABC123",
        hostSocketId: "h1",
        players: [Player(socketId: "h1", nickname: "Host")],
        status: .lobby,
        maxTracksPerPlayer: 3
    )

    @Test("updating with no arguments returns an identical room")
    func updatingNothing() {
        #expect(room.updating() == room)
    }

    @Test("updating replaces only the given fields")
    func updatingSomeFields() {
        let players = [Player(socketId: "s2", nickname: "Bob")]

        let updated = room.updating(players: players, status: .playing)

        #expect(updated.code == "ABC123")
        #expect(updated.hostSocketId == "h1")
        #expect(updated.players == players)
        #expect(updated.status == .playing)
        #expect(updated.maxTracksPerPlayer == 3)
    }

    @Test("Player.settingReady keeps the other fields")
    func playerSettingReady() {
        let player = Player(socketId: "s1", nickname: "Bob", score: 200)

        let ready = player.settingReady(true)

        #expect(ready.isReady)
        #expect(ready.score == 200)
        #expect(ready.nickname == "Bob")
    }
}
