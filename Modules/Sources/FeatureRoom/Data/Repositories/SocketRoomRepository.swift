import Foundation
import Core
import Networking

@MainActor
public final class SocketRoomRepository: RoomRepository {
    let socket: SocketClient
    static let defaultMaxTracks = 3
    private static let namespace = "/rooms"

    public let session: RoomSession

    private var isConnected: Bool = false

    public init(socket: SocketClient) {
        self.socket = socket
        self.session = RoomSession()
    }

    public func connect() async {
        guard !isConnected else { return }
        await socket.connect(namespace: Self.namespace)
        isConnected = true
        registerHandlers()
    }

    public func disconnect() {
        socket.disconnect()
        isConnected = false
        session.reset()
    }

    // MARK: - Outbound

    public func createRoom(nickname: String) async throws {
        session.localNickname = nickname
        try await socket.emit("room:create", payload: CreateRoomPayloadDTO(nickname: nickname))
    }

    public func joinRoom(code: String, nickname: String) async throws {
        session.localNickname = nickname
        try await socket.emit("room:join", payload: JoinRoomPayloadDTO(code: code, nickname: nickname))
    }

    public func leaveRoom() async throws {
        try await socket.emit("room:leave", payload: LeaveRoomPayloadDTO())
        let savedNickname = session.localNickname
        session.reset()
        session.localNickname = savedNickname
    }

    // MARK: - Preparation

    public func setMaxTracks(code: String, max: Int) async throws {
        try await socket.emit(
            "room:setMaxTracks",
            payload: SetMaxTracksPayloadDTO(code: code, maxTracksPerPlayer: max)
        )
    }

    public func startPreparation(code: String) async throws {
        try await socket.emit(
            "room:startPreparation",
            payload: StartPreparationPayloadDTO(code: code)
        )
    }

    public func addTrack(_ track: TrackIngestionPayload, code: String) async throws {
        let payload = TrackIngestionMapper.map(track, code: code)
        try await socket.emit("room:addTrack", payload: payload)
    }

    public func removeTrack(code: String, trackId: String) async throws {
        try await socket.emit(
            "room:removeTrack",
            payload: RemoveTrackPayloadDTO(code: code, trackId: trackId)
        )
    }

    public func setReady(code: String, isReady: Bool) async throws {
        try await socket.emit(
            "room:setReady",
            payload: SetReadyPayloadDTO(code: code, isReady: isReady)
        )
    }

    // MARK: - Game

    public func startGame(code: String) async throws {
        try await socket.emit("room:startGame", payload: StartGamePayloadDTO(code: code))
    }

    public func vote(code: String, forSocketId: String) async throws {
        session.localVote = forSocketId
        try await socket.emit("room:vote", payload: VotePayloadDTO(code: code, votedForSocketId: forSocketId))
    }

    public func nextRound(code: String) async throws {
        try await socket.emit("room:nextRound", payload: NextRoundPayloadDTO(code: code))
    }

    public func requestReplay(oldCode: String) async throws {
        try await socket.emit("room:replay", payload: ReplayPayloadDTO(code: oldCode))
    }
}
