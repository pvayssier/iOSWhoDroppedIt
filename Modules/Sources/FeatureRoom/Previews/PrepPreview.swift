import SwiftUI
import Factory
import FeatureRoom

// MARK: - Prep Previews
//
// Chaque variant enregistre un MockRoomRepository pré-rempli avec un état
// PREPARING configuré. Édite les params pour changer le scénario.

#Preview("Prep — Guest 0/3, personne prêt") {
    let room = RoomMocks.sampleRoomWithReadyMap(readyIndexes: [], maxTracksPerPlayer: 3)
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .preparing(
            room: room,
            myTracks: [],
            maxTracksPerPlayer: 3
        ))
        mock.session.setLocalNickname("Toi")
        return mock
    }
    return NavigationStack {
        PrepView(roomCode: "XK9MQ2", isHost: false, coordinator: RoomCoordinator())
    }
}

#Preview("Prep — Guest 2/3, 4 prêts sur 6") {
    let room = RoomMocks.sampleRoomWithReadyMap(readyIndexes: [1, 2, 3, 4], maxTracksPerPlayer: 3)
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .preparing(
            room: room,
            myTracks: [
                Track(id: "t1", title: "Midnight Drift", artist: "Æther Club",
                      albumCoverURL: nil, previewURL: URL(string: "about:blank")!,
                      durationSec: 204, isrc: "FR001", provider: .deezer),
                Track(id: "t2", title: "Velvet Hours", artist: "Soraya Lune",
                      albumCoverURL: nil, previewURL: URL(string: "about:blank")!,
                      durationSec: 241, isrc: "FR002", provider: .spotify),
            ],
            maxTracksPerPlayer: 3
        ))
        mock.session.setLocalNickname("Toi")
        return mock
    }
    return NavigationStack {
        PrepView(roomCode: "XK9MQ2", isHost: false, coordinator: RoomCoordinator())
    }
}

#Preview("Prep — Guest 3/3, bouton Prêt actif") {
    let room = RoomMocks.sampleRoomWithReadyMap(readyIndexes: [1, 3], maxTracksPerPlayer: 3)
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .preparing(
            room: room,
            myTracks: [
                Track(id: "t1", title: "Midnight Drift", artist: "Æther Club",
                      albumCoverURL: nil, previewURL: URL(string: "about:blank")!,
                      durationSec: 204, isrc: "FR001", provider: .deezer),
                Track(id: "t2", title: "Velvet Hours", artist: "Soraya Lune",
                      albumCoverURL: nil, previewURL: URL(string: "about:blank")!,
                      durationSec: 241, isrc: "FR002", provider: .spotify),
                Track(id: "t3", title: "After the Drop", artist: "KLR & Hôtel",
                      albumCoverURL: nil, previewURL: URL(string: "about:blank")!,
                      durationSec: 227, isrc: "FR003", provider: .deezer),
            ],
            maxTracksPerPlayer: 3
        ))
        mock.session.setLocalNickname("Toi")
        return mock
    }
    return NavigationStack {
        PrepView(roomCode: "XK9MQ2", isHost: false, coordinator: RoomCoordinator())
    }
}

#Preview("Prep — Guest déjà prêt (outline)") {
    let room = RoomMocks.sampleRoomWithReadyMap(readyIndexes: [1, 3, 5], maxTracksPerPlayer: 3)
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .preparing(
            room: room,
            myTracks: [
                Track(id: "t1", title: "Midnight Drift", artist: "Æther Club",
                      albumCoverURL: nil, previewURL: URL(string: "about:blank")!,
                      durationSec: 204, isrc: "FR001", provider: .deezer),
                Track(id: "t2", title: "Velvet Hours", artist: "Soraya Lune",
                      albumCoverURL: nil, previewURL: URL(string: "about:blank")!,
                      durationSec: 241, isrc: "FR002", provider: .spotify),
                Track(id: "t3", title: "After the Drop", artist: "KLR & Hôtel",
                      albumCoverURL: nil, previewURL: URL(string: "about:blank")!,
                      durationSec: 227, isrc: "FR003", provider: .deezer),
            ],
            maxTracksPerPlayer: 3
        ))
        mock.session.setLocalNickname("Toi")
        return mock
    }
    return NavigationStack {
        PrepView(roomCode: "XK9MQ2", isHost: false, coordinator: RoomCoordinator())
    }
}

#Preview("Prep — Host, en attente (2/5 prêts)") {
    let room = RoomMocks.sampleRoomWithReadyMap(readyIndexes: [1, 2], maxTracksPerPlayer: 3)
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .preparing(
            room: room,
            myTracks: [
                Track(id: "t1", title: "Around the World", artist: "Daft Punk",
                      albumCoverURL: nil, previewURL: URL(string: "about:blank")!,
                      durationSec: 425, isrc: "FR100", provider: .deezer),
            ],
            maxTracksPerPlayer: 3
        ))
        mock.session.setLocalNickname("Marco")
        return mock
    }
    return NavigationStack {
        PrepView(roomCode: "XK9MQ2", isHost: true, coordinator: RoomCoordinator())
    }
}

#Preview("Prep — Host, tous prêts (Lancer actif)") {
    let room = RoomMocks.sampleRoomWithReadyMap(readyIndexes: [1, 2, 3, 4, 5], maxTracksPerPlayer: 3)
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .preparing(
            room: room,
            myTracks: [
                Track(id: "t1", title: "Around the World", artist: "Daft Punk",
                      albumCoverURL: nil, previewURL: URL(string: "about:blank")!,
                      durationSec: 425, isrc: "FR100", provider: .deezer),
                Track(id: "t2", title: "Blinding Lights", artist: "The Weeknd",
                      albumCoverURL: nil, previewURL: URL(string: "about:blank")!,
                      durationSec: 200, isrc: "FR101", provider: .spotify),
                Track(id: "t3", title: "Bohemian Rhapsody", artist: "Queen",
                      albumCoverURL: nil, previewURL: URL(string: "about:blank")!,
                      durationSec: 354, isrc: "FR102", provider: .deezer),
            ],
            maxTracksPerPlayer: 3
        ))
        mock.session.setLocalNickname("Marco")
        return mock
    }
    return NavigationStack {
        PrepView(roomCode: "XK9MQ2", isHost: true, coordinator: RoomCoordinator())
    }
}
