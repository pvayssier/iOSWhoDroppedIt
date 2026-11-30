import SwiftUI
import Factory
import FeatureGame
import Core
import FeatureRoom
import FeatureRoomPreviews

// MARK: - Game Previews

#Preview("Game — Voteur (vote en cours)") {
    let room = RoomMocks.sampleRoom()
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .voting(
            room: room,
            track: PlayingTrackInfo(
                trackId: "preview-1",
                title: "Midnight Drift",
                artist: "Æther Club",
                albumCoverURL: nil,
                previewURL: URL(string: "about:blank")!
            ),
            isLocalDropper: false,
            voteCount: 2,
            expectedVotes: 5
        ))
        mock.session.setLocalNickname("Toi")
        return mock
    }
    return NavigationStack {
        GameView(roomCode: "XK9MQ2", isHost: false, onReveal: {})
    }
}

#Preview("Game — Voteur (déjà voté)") {
    let room = RoomMocks.sampleRoom()
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .voting(
            room: room,
            track: PlayingTrackInfo(
                trackId: "preview-1",
                title: "Velvet Hours",
                artist: "Soraya Lune",
                albumCoverURL: nil,
                previewURL: URL(string: "about:blank")!
            ),
            isLocalDropper: false,
            voteCount: 3,
            expectedVotes: 5
        ))
        mock.session.setLocalNickname("Toi")
        mock.session.setLocalVote("host-001")
        return mock
    }
    return NavigationStack {
        GameView(roomCode: "XK9MQ2", isHost: false, onReveal: {})
    }
}

#Preview("Game — Host (avec play/pause)") {
    let room = RoomMocks.sampleRoom()
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .voting(
            room: room,
            track: PlayingTrackInfo(
                trackId: "preview-1",
                title: "After the Drop",
                artist: "KLR & Hôtel",
                albumCoverURL: nil,
                previewURL: URL(string: "about:blank")!
            ),
            isLocalDropper: false,
            voteCount: 1,
            expectedVotes: 5
        ))
        mock.session.setLocalNickname("Marco")
        return mock
    }
    return NavigationStack {
        GameView(roomCode: "XK9MQ2", isHost: true, onReveal: {})
    }
}

#Preview("Game — Dropper (panel d'attente)") {
    let room = RoomMocks.sampleRoom()
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .voting(
            room: room,
            track: PlayingTrackInfo(
                trackId: "preview-1",
                title: "Crystal Static",
                artist: "Vox Mira",
                albumCoverURL: nil,
                previewURL: URL(string: "about:blank")!
            ),
            isLocalDropper: true,
            voteCount: 2,
            expectedVotes: 5
        ))
        mock.session.setLocalNickname("Marco")
        return mock
    }
    return NavigationStack {
        GameView(roomCode: "XK9MQ2", isHost: true, onReveal: {})
    }
}
