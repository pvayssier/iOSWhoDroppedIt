import Foundation
import Core

/// Tracks de référence pour les previews du Game.
/// Le `previewURL` pointe vers une URL non-jouable → AVPlayer échoue
/// silencieusement, le visuel reste correct (timer + banner + grille).
public enum GameMocks {

    public static let trackMidnightDrift = PlayingTrackInfo(
        trackId: "deezer:midnight-drift",
        title: "Midnight Drift",
        artist: "Æther Club",
        albumCoverURL: nil,
        previewURL: URL(string: "about:blank")!
    )

    public static let trackVelvetHours = PlayingTrackInfo(
        trackId: "spotify:velvet-hours",
        title: "Velvet Hours",
        artist: "Soraya Lune & The Galactic Drift Orchestra",  // titre long → test ellipsize
        albumCoverURL: nil,
        previewURL: URL(string: "about:blank")!
    )

    public static let trackAfterTheDrop = PlayingTrackInfo(
        trackId: "deezer:after-the-drop",
        title: "After the Drop",
        artist: "KLR & Hôtel",
        albumCoverURL: URL(string: "https://e-cdns-images.dzcdn.net/images/cover/d8e9f1/600x600.jpg"),
        previewURL: URL(string: "about:blank")!
    )
}
