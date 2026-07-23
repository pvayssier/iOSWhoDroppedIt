import SwiftUI
import Factory
import FeatureGame
import FeatureRoom

// MARK: - Game Previews
//
// On enregistre un MockRoomRepository pré-rempli avec une session "voting"
// (track en cours + dropper local ou pas). Le GameViewModel injecté lit
// l'AudioPlayer + la session — le visuel reflète exactement le state mocké.
//
// AVPlayer essaie de jouer `about:blank` → échoue silencieusement, le timer
// + la grille restent visuels.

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
        GameView(roomCode: "XK9MQ2", isHost: false) {}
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
        mock.session.setLocalVote("host-001")  // a voté pour Marco
        return mock
    }
    return NavigationStack {
        GameView(roomCode: "XK9MQ2", isHost: false) {}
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
        GameView(roomCode: "XK9MQ2", isHost: true) {}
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
            isLocalDropper: true,    // ← c'est NOUS le dropper
            voteCount: 2,
            expectedVotes: 5
        ))
        mock.session.setLocalNickname("Marco")
        return mock
    }
    return NavigationStack {
        GameView(roomCode: "XK9MQ2", isHost: true) {}
    }
}
