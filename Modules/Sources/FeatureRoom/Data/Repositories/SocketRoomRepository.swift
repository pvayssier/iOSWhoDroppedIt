import Foundation
import Core
import Networking

@MainActor
public final class SocketRoomRepository: RoomRepository {
    private let socket: SocketClient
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

    // MARK: - Inbound — mise à jour de la session

    private func registerHandlers() {
        let session = self.session

        socket.on("room:created", as: RoomSnapshotDTO.self) { dto in
            session.room = RoomMapper.map(dto)
            session.maxTracksPerPlayer = dto.maxTracksPerPlayer ?? 3
            session.gameState = .lobby
        }
        socket.on("room:joined", as: RoomSnapshotDTO.self) { dto in
            session.room = RoomMapper.map(dto)
            session.maxTracksPerPlayer = dto.maxTracksPerPlayer ?? 3
            // Rejoindre une room déjà en préparation : on récupère les tracks
            // déjà prises pour ne pas les reproposer dans la recherche.
            if let keys = RoomMapper.takenKeys(dto.takenTracks) {
                session.setTakenTrackKeys(keys)
            }
            session.gameState = .lobby
        }
        socket.on("room:playerJoined", as: PlayerJoinedDTO.self) { dto in
            guard let current = session.room else { return }
            var updated = current.players
            updated.append(RoomMapper.map(dto))
            session.room = Room(
                code: current.code,
                hostSocketId: current.hostSocketId,
                players: updated,
                status: current.status,
                maxTracksPerPlayer: current.maxTracksPerPlayer
            )
        }
        socket.on("room:playerLeft", as: PlayerLeftDTO.self) { dto in
            guard let current = session.room else { return }
            let filtered = current.players.filter { $0.socketId != dto.socketId }
            session.room = Room(
                code: current.code,
                hostSocketId: current.hostSocketId,
                players: filtered,
                status: current.status,
                maxTracksPerPlayer: current.maxTracksPerPlayer
            )
        }

        // Preparation phase
        socket.on("room:maxTracksUpdated", as: MaxTracksUpdatedDTO.self) { dto in
            session.maxTracksPerPlayer = dto.maxTracksPerPlayer
            if let current = session.room {
                session.room = Room(
                    code: current.code,
                    hostSocketId: current.hostSocketId,
                    players: current.players,
                    status: current.status,
                    maxTracksPerPlayer: dto.maxTracksPerPlayer
                )
            }
        }
        socket.on("room:preparationStarted", as: PreparationStartedDTO.self) { dto in
            session.maxTracksPerPlayer = dto.maxTracksPerPlayer
            session.setTakenTrackKeys(RoomMapper.takenKeys(dto.takenTracks) ?? [])
            if let current = session.room {
                session.room = Room(
                    code: current.code,
                    hostSocketId: current.hostSocketId,
                    players: dto.players.map(RoomMapper.map),
                    status: .preparing,
                    maxTracksPerPlayer: dto.maxTracksPerPlayer
                )
            }
            session.gameState = .preparing
        }
        socket.on("room:trackAdded", as: TrackAddedDTO.self) { dto in
            session.trackCount += 1
            if let keys = RoomMapper.takenKeys(dto.takenTracks) {
                session.setTakenTrackKeys(keys)
            }
        }
        socket.on("room:trackRemoved", as: TrackRemovedDTO.self) { dto in
            session.trackCount = max(0, session.trackCount - 1)
            if let keys = RoomMapper.takenKeys(dto.takenTracks) {
                session.setTakenTrackKeys(keys)
            }
        }
        socket.on("room:myTracks", as: MyTracksDTO.self) { dto in
            // Filtrage : ignore les tracks sans previewURL valide.
            session.myTracks = dto.tracks.compactMap(RoomMapper.map)
        }
        socket.on("room:playerReadyChanged", as: PlayerReadyChangedDTO.self) { dto in
            session.setPlayerReady(socketId: dto.socketId, isReady: dto.isReady)
        }

        // Game phase
        socket.on("room:gameStarted", as: GameStartedDTO.self) { dto in
            session.gameState = .voting
            if let current = session.room {
                session.room = Room(
                    code: current.code,
                    hostSocketId: current.hostSocketId,
                    players: dto.players.map(RoomMapper.map),
                    status: .playing,
                    maxTracksPerPlayer: current.maxTracksPerPlayer
                )
            }
        }
        socket.on("room:trackPlaying", as: TrackPlayingDTO.self) { dto in
            guard let preview = URL(string: dto.previewUrl) else {
                session.lastError = "Lien audio invalide"
                return
            }
            session.currentTrack = PlayingTrackInfo(
                trackId: dto.trackId,
                title: dto.title,
                artist: dto.artist,
                albumCoverURL: dto.albumCover.flatMap(URL.init(string:)),
                previewURL: preview
            )
            session.isLocalDropper = dto.isYours ?? false
            session.expectedVoteCount = dto.expectedVotes ?? 0
            session.voteCount = 0
            session.localVote = nil
            session.currentReveal = nil
            session.gameState = .voting
        }
        socket.on("room:voteUpdate", as: VoteUpdateDTO.self) { dto in
            session.voteCount = dto.totalVotes
            session.expectedVoteCount = dto.expectedVotes
        }
        socket.on("room:reveal", as: RevealDTO.self) { dto in
            session.currentReveal = RoomMapper.map(dto)
            session.gameState = .revealing
        }
        socket.on("room:gameEnded", as: GameEndedDTO.self) { dto in
            session.finalScores = dto.finalScores.map(RoomMapper.map)
            session.gameState = .ended
            session.currentTrack = nil
        }

        // Replay
        socket.on("room:replayReady", as: RoomSnapshotDTO.self) { dto in
            let savedNickname = session.localNickname
            session.reset()
            session.room = RoomMapper.map(dto)
            session.maxTracksPerPlayer = dto.maxTracksPerPlayer ?? 3
            session.localNickname = savedNickname
            session.gameState = .lobby
        }

        socket.on("room:error", as: RoomErrorDTO.self) { dto in
            session.lastError = RoomMapper.errorMessage(for: dto.reason)
        }
    }
}
