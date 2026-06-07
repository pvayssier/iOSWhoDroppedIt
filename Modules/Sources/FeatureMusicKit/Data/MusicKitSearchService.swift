import Foundation
import MusicKit
import Core

/// Implémentation MusicKit côté device.
///
/// MusicKit fait l'auth pour nous : il utilise le compte Apple ID de l'utilisateur
/// + le storefront du device. Aucune clé Developer à gérer côté iOS (contrairement
/// au call API REST Apple Music côté serveur).
///
/// L'utilisateur doit AUTORISER l'accès à Apple Music la première fois
/// (`MusicAuthorization.request()`) — c'est un prompt système natif.
public final class MusicKitSearchService: AppleMusicSearchService {
    public init() {}

    public func search(query: String, limit: Int) async throws -> [AppleMusicTrack] {
        // Demande l'autorisation si pas encore accordée.
        let status = await MusicAuthorization.request()
        guard status == .authorized else {
            Log.music.warning("MusicKit authorization not granted: \(String(describing: status))")
            return []
        }

        var request = MusicCatalogSearchRequest(term: query, types: [Song.self])
        request.limit = limit
        let response = try await request.response()

        return response.songs.compactMap { song in
            guard let isrc = song.isrc else { return nil } // pas d'ISRC = inutile pour le cross-provider
            return AppleMusicTrack(
                id: song.id.rawValue,
                isrc: isrc,
                title: song.title,
                artist: song.artistName,
                albumCoverURL: song.artwork?.url(width: 600, height: 600),
                previewURL: song.previewAssets?.first?.url,
                durationSec: Int(song.duration ?? 30)
            )
        }
    }
}
