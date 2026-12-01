import Testing
import Foundation
@testable import FeatureRoom

@MainActor
@Suite("SocketRoomRepository")
struct SocketRoomRepositoryTests {

    private static let snapshot = """
    {"code":"ABC123","hostSocketId":"h1","maxTracksPerPlayer":2,
     "players":[{"socketId":"h1","nickname":"Host"},{"socketId":"s2","nickname":"Bob","isReady":true}],
     "takenTracks":[{"trackId":"deezer:1","isrc":"FR001"}]}
    """

    private func makeConnectedRepository() async -> (SocketRoomRepository, FakeSocketClient) {
        let socket = FakeSocketClient()
        let repository = SocketRoomRepository(socket: socket)
        await repository.connect()
        return (repository, socket)
    }

    // MARK: - Connection

    @Test("connect joins the rooms namespace only once")
    func connectIsIdempotent() async {
        let (repository, socket) = await makeConnectedRepository()
        await repository.connect()

        #expect(socket.connectedNamespaces == ["/rooms"])
    }

    @Test("disconnect closes the socket and resets the session")
    func disconnectResetsSession() async {
        let (repository, socket) = await makeConnectedRepository()
        socket.deliver("room:created", Self.snapshot)

        repository.disconnect()

        #expect(socket.disconnectCount == 1)
        #expect(repository.session.room == nil)
    }

    // MARK: - Outbound

    @Test("createRoom stores the local nickname and emits room:create")
    func createRoomEmits() async throws {
        let (repository, socket) = await makeConnectedRepository()

        try await repository.createRoom(nickname: "Marco")

        #expect(repository.session.localNickname == "Marco")
        #expect(socket.emittedEvents == ["room:create"])
        #expect(socket.emitted.first?.json["nickname"] as? String == "Marco")
    }

    @Test("vote records the local vote before emitting")
    func voteRecordsLocalVote() async throws {
        let (repository, socket) = await makeConnectedRepository()

        try await repository.vote(code: "ABC123", forSocketId: "s2")

        #expect(repository.session.localVote == "s2")
        #expect(socket.emitted.first?.json["votedForSocketId"] as? String == "s2")
    }

    @Test("leaveRoom resets the session but keeps the nickname")
    func leaveRoomKeepsNickname() async throws {
        let (repository, socket) = await makeConnectedRepository()
        try await repository.createRoom(nickname: "Marco")
        socket.deliver("room:created", Self.snapshot)

        try await repository.leaveRoom()

        #expect(repository.session.room == nil)
        #expect(repository.session.localNickname == "Marco")
        #expect(socket.emittedEvents.last == "room:leave")
    }

    // MARK: - Lobby events

    @Test("room:joined maps the room, the track limit and the taken tracks")
    func roomJoinedUpdatesSession() async {
        let (repository, socket) = await makeConnectedRepository()

        socket.deliver("room:joined", Self.snapshot)

        let session = repository.session
        #expect(session.room?.code == "ABC123")
        #expect(session.room?.players.map(\.nickname) == ["Host", "Bob"])
        #expect(session.maxTracksPerPlayer == 2)
        #expect(session.takenTrackKeys == ["DEEZER:1", "FR001"])
        #expect(session.gameState == .lobby)
    }

    @Test("room:playerJoined and room:playerLeft update the player list")
    func playerJoinAndLeave() async {
        let (repository, socket) = await makeConnectedRepository()
        socket.deliver("room:created", Self.snapshot)

        socket.deliver("room:playerJoined", #"{"socketId":"s3","nickname":"Alice"}"#)
        #expect(repository.session.room?.players.map(\.socketId) == ["h1", "s2", "s3"])

        socket.deliver("room:playerLeft", #"{"socketId":"s2","nickname":"Bob"}"#)
        #expect(repository.session.room?.players.map(\.socketId) == ["h1", "s3"])
    }

    @Test("room:maxTracksUpdated updates both the session and the room")
    func maxTracksUpdated() async {
        let (repository, socket) = await makeConnectedRepository()
        socket.deliver("room:created", Self.snapshot)

        socket.deliver("room:maxTracksUpdated", #"{"maxTracksPerPlayer":5}"#)

        #expect(repository.session.maxTracksPerPlayer == 5)
        #expect(repository.session.room?.maxTracksPerPlayer == 5)
    }

    @Test("room:error is mapped to a user-facing message")
    func roomErrorMapped() async {
        let (repository, socket) = await makeConnectedRepository()

        socket.deliver("room:error", #"{"reason":"MAX_TRACKS_REACHED"}"#)

        #expect(repository.session.lastError == "Tu as atteint ta limite de musiques.")
    }

    // MARK: - Preparation events

    @Test("room:preparationStarted moves the room to the preparing phase")
    func preparationStarted() async {
        let (repository, socket) = await makeConnectedRepository()
        socket.deliver("room:created", Self.snapshot)

        socket.deliver("room:preparationStarted", """
        {"code":"ABC123","maxTracksPerPlayer":3,"players":[{"socketId":"h1","nickname":"Host"}],"takenTracks":[]}
        """)

        #expect(repository.session.gameState == .preparing)
        #expect(repository.session.room?.status == .preparing)
        #expect(repository.session.room?.players.count == 1)
        #expect(repository.session.takenTrackKeys.isEmpty)
    }

    @Test("room:trackRemoved never makes the track count negative")
    func trackCountNeverNegative() async {
        let (repository, socket) = await makeConnectedRepository()

        socket.deliver("room:trackRemoved", #"{"trackId":"t1"}"#)

        #expect(repository.session.trackCount == 0)
    }

    // MARK: - Game events

    @Test("room:trackPlaying starts a new voting round")
    func trackPlayingStartsRound() async {
        let (repository, socket) = await makeConnectedRepository()
        repository.session.setLocalVote("s2")
        repository.session.setVoteProgress(count: 3, expected: 3)

        socket.deliver("room:trackPlaying", """
        {"trackId":"t1","previewUrl":"https://cdn.example.com/p.mp3","title":"Song","artist":"Artist",
         "albumCover":"https://cdn.example.com/c.jpg","isYours":true,"expectedVotes":2}
        """)

        let session = repository.session
        #expect(session.currentTrack?.title == "Song")
        #expect(session.currentTrack?.albumCoverURL?.absoluteString == "https://cdn.example.com/c.jpg")
        #expect(session.isLocalDropper)
        #expect(session.expectedVoteCount == 2)
        #expect(session.voteCount == 0)
        #expect(session.localVote == nil)
        #expect(session.gameState == .voting)
    }

    @Test("room:reveal then room:gameEnded drive the end of the game")
    func revealThenGameEnded() async {
        let (repository, socket) = await makeConnectedRepository()

        socket.deliver("room:reveal", """
        {"trackId":"t1","ownerSocketId":"s2","votes":{"h1":"s2"},"deltas":{"h1":100},
         "scores":[{"socketId":"h1","nickname":"Host","score":100}]}
        """)
        #expect(repository.session.gameState == .revealing)
        #expect(repository.session.currentReveal?.ownerSocketId == "s2")

        socket.deliver("room:gameEnded", #"{"finalScores":[{"socketId":"h1","nickname":"Host","score":100}]}"#)
        #expect(repository.session.gameState == .ended)
        #expect(repository.session.finalScores?.first?.score == 100)
        #expect(repository.session.currentTrack == nil)
    }

    @Test("room:replayReady loads the new room and keeps the nickname")
    func replayReady() async {
        let (repository, socket) = await makeConnectedRepository()
        repository.session.setLocalNickname("Marco")
        repository.session.setGameState(.ended)

        socket.deliver("room:replayReady", Self.snapshot)

        #expect(repository.session.room?.code == "ABC123")
        #expect(repository.session.localNickname == "Marco")
        #expect(repository.session.gameState == .lobby)
    }
}
