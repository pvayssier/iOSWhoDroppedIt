import SwiftUI
import Factory
import FeatureGame
import FeatureRoom

// MARK: - Reveal Previews
//
// Le mock pré-remplit la session avec un RoundReveal complet (voté + scoré).
// Édite `RoomMocks.sampleReveal` pour changer le dropper, les votes ou les scores.

#Preview("Reveal — Bien deviné") {
    let room = RoomMocks.sampleRoom()
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .revealing(
            room: room,
            reveal: RoomMocks.sampleReveal(ownerSocketId: "host-001")
        ))
        mock.session.setLocalNickname("Toi")
        return mock
    }
    return NavigationStack {
        RevealView(roomCode: "XK9MQ2", isHost: false)
    }
}

#Preview("Reveal — Host") {
    let room = RoomMocks.sampleRoom()
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .revealing(
            room: room,
            reveal: RoomMocks.sampleReveal(ownerSocketId: "p-004")  // Sam a drop
        ))
        mock.session.setLocalNickname("Marco")
        return mock
    }
    return NavigationStack {
        RevealView(roomCode: "XK9MQ2", isHost: true)
    }
}

#Preview("Reveal — Game ended (Terminer)") {
    let room = RoomMocks.sampleRoom()
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .ended(
            room: room,
            finalScores: RoomMocks.sampleFinalScores()
        ))
        mock.session.setLocalNickname("Toi")
        // On garde aussi le dernier reveal pour rendre la grille + les badges
        mock.session.setCurrentReveal(RoomMocks.sampleReveal(ownerSocketId: "p-004"))
        return mock
    }
    return NavigationStack {
        RevealView(roomCode: "XK9MQ2", isHost: true)
    }
}
