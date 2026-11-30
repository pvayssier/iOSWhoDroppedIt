import Foundation
import Core

extension SocketRoomRepository {
    func registerHandlers() {
        registerLobbyHandlers()
        registerPreparationHandlers()
        registerGameHandlers()
        socket.on("room:error", as: RoomErrorDTO.self) { [session] dto in
            session.lastError = RoomMapper.errorMessage(for: dto.reason)
        }
    }

    // MARK: - Lobby

    private func registerLobbyHandlers() {
        let session = self.session

        socket.on("room:created", as: RoomSnapshotDTO.self) { dto in
            session.room = RoomMapper.map(dto)
            session.maxTracksPerPlayer = dto.maxTracksPerPlayer ?? Self.defaultMaxTracks
            session.gameState = .lobby
        }
        socket.on("room:joined", as: RoomSnapshotDTO.self) { dto in
            session.room = RoomMapper.map(dto)
            session.maxTracksPerPlayer = dto.maxTracksPerPlayer ?? Self.defaultMaxTracks
            if let keys = RoomMapper.takenKeys(dto.takenTracks) {
                session.setTakenTrackKeys(keys)
            }
            session.gameState = .lobby
        }
        socket.on("room:playerJoined", as: PlayerJoinedDTO.self) { dto in
            guard let room = session.room else { return }
            session.room = room.updating(players: room.players + [RoomMapper.map(dto)])
        }
        socket.on("room:playerLeft", as: PlayerLeftDTO.self) { dto in
            guard let room = session.room else { return }
            session.room = room.updating(players: room.players.filter { $0.socketId != dto.socketId })
        }
        socket.on("room:maxTracksUpdated", as: MaxTracksUpdatedDTO.self) { dto in
            session.maxTracksPerPlayer = dto.maxTracksPerPlayer
            session.room = session.room?.updating(maxTracksPerPlayer: dto.maxTracksPerPlayer)
        }
        socket.on("room:replayReady", as: RoomSnapshotDTO.self) { dto in
            let savedNickname = session.localNickname
            session.reset()
            session.room = RoomMapper.map(dto)
            session.maxTracksPerPlayer = dto.maxTracksPerPlayer ?? Self.defaultMaxTracks
            session.localNickname = savedNickname
            session.gameState = .lobby
        }
    }

    // MARK: - Preparation

    private func registerPreparationHandlers() {
        let session = self.session

        socket.on("room:preparationStarted", as: PreparationStartedDTO.self) { dto in
            session.maxTracksPerPlayer = dto.maxTracksPerPlayer
            session.setTakenTrackKeys(RoomMapper.takenKeys(dto.takenTracks) ?? [])
            session.room = session.room?.updating(
                players: dto.players.map(RoomMapper.map),
                status: .preparing,
                maxTracksPerPlayer: dto.maxTracksPerPlayer
            )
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
            session.myTracks = dto.tracks.compactMap(RoomMapper.map)
        }
        socket.on("room:playerReadyChanged", as: PlayerReadyChangedDTO.self) { dto in
            session.setPlayerReady(socketId: dto.socketId, isReady: dto.isReady)
        }
    }

    // MARK: - Game

    private func registerGameHandlers() {
        let session = self.session

        socket.on("room:gameStarted", as: GameStartedDTO.self) { dto in
            session.gameState = .voting
            session.room = session.room?.updating(
                players: dto.players.map(RoomMapper.map),
                status: .playing
            )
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
    }
}
