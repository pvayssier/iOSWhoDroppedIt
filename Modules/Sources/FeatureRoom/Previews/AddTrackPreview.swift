import SwiftUI
import Factory
import FeatureRoom

// MARK: - AddTrack Previews
//
// On enregistre un MockMusicSearchRepository qui retourne RoomMocks.sampleTracks
// avec un filtrage naïf sur la query. Tape dans la search bar du preview pour
// voir le filtrage en direct.

#Preview("AddTrack — Idle (vide)") {
    Container.shared.musicSearchRepository.register {
        MockMusicSearchRepository()
    }
    Container.shared.roomRepository.register {
        MockRoomRepository(initialState: .ready(room: RoomMocks.sampleRoom()))
    }
    return NavigationStack {
        AddTrackView(roomCode: "XK9MQ2", onConfirmed: {})
    }
}

#Preview("AddTrack — Résultats nombreux") {
    Container.shared.musicSearchRepository.register {
        let many = (0..<12).map { i in
            Track(
                id: "preview:\(i)",
                title: "Track number \(i + 1)",
                artist: "Artiste \(i + 1)",
                albumCoverURL: nil,
                previewURL: URL(string: "about:blank")!,
                durationSec: 180 + i * 7,
                isrc: nil,
                provider: i.isMultiple(of: 2) ? .deezer : .spotify
            )
        }
        return MockMusicSearchRepository(results: many)
    }
    Container.shared.roomRepository.register {
        MockRoomRepository(initialState: .ready(room: RoomMocks.sampleRoom()))
    }
    return NavigationStack {
        AddTrackView(roomCode: "XK9MQ2", onConfirmed: {})
    }
}

#Preview("AddTrack — Réseau lent (1.5s)") {
    Container.shared.musicSearchRepository.register {
        MockMusicSearchRepository(delay: .milliseconds(1500))
    }
    Container.shared.roomRepository.register {
        MockRoomRepository(initialState: .ready(room: RoomMocks.sampleRoom()))
    }
    return NavigationStack {
        AddTrackView(roomCode: "XK9MQ2", onConfirmed: {})
    }
}
