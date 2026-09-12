import Foundation

/// Contrat repository côté Domain.
///
/// Les events serveur ne sont plus exposés via AsyncStream — ils mettent à
/// jour la `RoomSession` @Observable que toutes les ViewModels observent.
/// → multi-consumer gratuit (Lobby + Game + Search peuvent observer en parallèle).
@MainActor
public protocol RoomRepository: AnyObject {
    /// État partagé de la session. La même instance est retournée à chaque appel
    /// (singleton dans le DI container).
    var session: RoomSession { get }

    func connect() async

    func disconnect()

    func createRoom(nickname: String) async throws
    func joinRoom(code: String, nickname: String) async throws
    func leaveRoom() async throws

    // Phase LOBBY (host)
    func setMaxTracks(code: String, max: Int) async throws
    func startPreparation(code: String) async throws

    // Phase PREPARING
    func addTrack(_ track: TrackIngestionPayload, code: String) async throws
    func removeTrack(code: String, trackId: String) async throws
    func setReady(code: String, isReady: Bool) async throws

    // Phase PREPARING → PLAYING (host)
    func startGame(code: String) async throws

    // Phase PLAYING
    func vote(code: String, forSocketId: String) async throws
    func nextRound(code: String) async throws

    // Phase ENDED
    /// Demande à rejoindre/initier le "replay" de l'ancienne room `oldCode`.
    /// Le serveur convergera tous les joueurs ayant cliqué Rejouer dans la
    /// même nouvelle room via son replayMap.
    func requestReplay(oldCode: String) async throws
}

/// Payload d'ajout — accepte les champs minimum pour que le back résolve un previewUrl.
public struct TrackIngestionPayload: Sendable, Equatable {
    /// Id de la track chez son provider (ex. `deezer:3135556`). C'est la clé
    /// d'unicité dans la room : le `/search` Deezer ne renvoyant pas d'ISRC,
    /// c'est souvent la seule identité disponible.
    public let providerTrackId: String?
    public let isrc: String?
    public let title: String
    public let artist: String
    public let albumCoverURL: URL?
    public let previewURL: URL?
    public let durationSec: Int?
    public let provider: MusicProvider

    public init(
        providerTrackId: String?,
        isrc: String?,
        title: String,
        artist: String,
        albumCoverURL: URL?,
        previewURL: URL?,
        durationSec: Int?,
        provider: MusicProvider
    ) {
        self.providerTrackId = providerTrackId
        self.isrc = isrc
        self.title = title
        self.artist = artist
        self.albumCoverURL = albumCoverURL
        self.previewURL = previewURL
        self.durationSec = durationSec
        self.provider = provider
    }
}
