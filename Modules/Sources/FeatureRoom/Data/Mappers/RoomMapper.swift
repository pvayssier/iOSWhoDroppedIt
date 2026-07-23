import Foundation

/// DTO ↔ Entity — isole le format wire des entités domaine.
enum RoomMapper {
    static func map(_ dto: RoomSnapshotDTO, status: RoomStatus = .lobby) -> Room {
        Room(
            code: dto.code,
            hostSocketId: dto.hostSocketId ?? "",
            players: dto.players.map(map),
            status: status,
            maxTracksPerPlayer: dto.maxTracksPerPlayer ?? 3
        )
    }

    static func map(_ dto: PlayerDTO) -> Player {
        Player(
            socketId: dto.socketId,
            nickname: dto.nickname,
            score: dto.score ?? 0,
            isReady: dto.isReady ?? false
        )
    }

    static func map(_ dto: PlayerJoinedDTO) -> Player {
        Player(socketId: dto.socketId, nickname: dto.nickname)
    }

    static func map(_ dto: PlayerScoreDTO) -> PlayerScore {
        PlayerScore(socketId: dto.socketId, nickname: dto.nickname, score: dto.score)
    }

    static func map(_ dto: RevealDTO) -> RoundReveal {
        RoundReveal(
            trackId: dto.trackId,
            ownerSocketId: dto.ownerSocketId,
            votes: dto.votes,
            deltas: dto.deltas,
            scores: dto.scores.map(map)
        )
    }

    /// Map d'un NormalizedTrackDTO (venant de `room:myTracks`) vers un Track domain.
    /// Retourne nil si le previewURL est invalide.
    static func map(_ dto: NormalizedTrackDTO) -> Track? {
        guard let preview = URL(string: dto.previewUrl), !dto.previewUrl.isEmpty else { return nil }
        let provider = MusicProvider(rawValue: dto.provider) ?? .deezer
        return Track(
            id: dto.id,
            title: dto.title,
            artist: dto.artist,
            albumCoverURL: URL(string: dto.albumCover),
            previewURL: preview,
            durationSec: dto.durationSec,
            isrc: dto.isrc,
            provider: provider
        )
    }
}

enum TrackIngestionMapper {
    static func map(_ payload: TrackIngestionPayload, code: String) -> AddTrackPayloadDTO {
        AddTrackPayloadDTO(
            code: code,
            track: TrackIngestionDTO(
                isrc: payload.isrc,
                title: payload.title,
                artist: payload.artist,
                albumCover: payload.albumCoverURL?.absoluteString,
                previewUrl: payload.previewURL?.absoluteString,
                durationSec: payload.durationSec,
                provider: payload.provider.rawValue
            )
        )
    }
}
