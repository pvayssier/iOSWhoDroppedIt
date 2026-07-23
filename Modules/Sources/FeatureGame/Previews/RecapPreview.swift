import SwiftUI
import Factory
import FeatureGame
import FeatureRoom

// MARK: - Recap Previews
//
// Pré-remplit la session en état `.ended` avec un classement final issu
// de RoomMocks. Édite RoomMocks.sampleFinalScores pour changer la donne.

#Preview("Recap — Default (you 3rd)") {
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .ended(
            room: RoomMocks.sampleRoom(),
            finalScores: RoomMocks.sampleFinalScores()
        ))
        mock.session.setLocalNickname("Toi")
        return mock
    }
    return NavigationStack {
        RecapView(
            roomCode: "XK9MQ2",
            isHost: false,
            onGoHome: {},
            onReplayReady: { _ in }
        )
    }
}

#Preview("Recap — Vous gagnez") {
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .ended(
            room: RoomMocks.sampleRoom(),
            finalScores: [
                PlayerScore(socketId: "self", nickname: "Toi", score: 87),
                PlayerScore(socketId: "p1", nickname: "Léa", score: 74),
                PlayerScore(socketId: "p2", nickname: "Sam", score: 71),
                PlayerScore(socketId: "p3", nickname: "Inès", score: 63),
                PlayerScore(socketId: "p4", nickname: "Marco", score: 58),
                PlayerScore(socketId: "p5", nickname: "Yuki", score: 41),
            ]
        ))
        mock.session.setLocalNickname("Toi")
        return mock
    }
    return NavigationStack {
        RecapView(
            roomCode: "XK9MQ2",
            isHost: true,
            onGoHome: {},
            onReplayReady: { _ in }
        )
    }
}

#Preview("Recap — 3 joueurs uniquement (pas de standings)") {
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .ended(
            room: RoomMocks.sampleRoom(players: Array(RoomMocks.samplePlayers.prefix(3))),
            finalScores: [
                PlayerScore(socketId: "p1", nickname: "Léa", score: 28),
                PlayerScore(socketId: "self", nickname: "Toi", score: 19),
                PlayerScore(socketId: "p2", nickname: "Marco", score: 12),
            ]
        ))
        mock.session.setLocalNickname("Toi")
        return mock
    }
    return NavigationStack {
        RecapView(
            roomCode: "XK9MQ2",
            isHost: false,
            onGoHome: {},
            onReplayReady: { _ in }
        )
    }
}
