import SwiftUI
import Factory
import FeatureRoom

// MARK: - Lobby Previews
//
// Chaque preview enregistre son MockRoomRepository en singleton du Container
// Factory. Le LobbyViewModel injecté lira la session pré-remplie par le mock.
//
// Pour modifier les données : édite directement RoomMocks.swift OU passe une
// `Room` custom en paramètre du MockRoomRepository.

#Preview("Lobby — Ready (6 joueurs)") {
    Container.shared.roomRepository.register {
        MockRoomRepository(initialState: .ready(room: RoomMocks.sampleRoom()))
    }
    return NavigationStack {
        LobbyView(action: .create(nickname: "Toi"), coordinator: RoomCoordinator())
    }
}

#Preview("Lobby — Ready (2 joueurs, pool vide)") {
    let room = RoomMocks.sampleRoom(players: RoomMocks.twoPlayers)
    Container.shared.roomRepository.register {
        let mock = MockRoomRepository(initialState: .ready(room: room))
        mock.session.setTrackCount(0)  // override pour voir "Lancer" disabled
        return mock
    }
    NavigationStack {
        LobbyView(action: .create(nickname: "Marco"), coordinator: RoomCoordinator())
    }
}

#Preview("Lobby — Connecting") {
    Container.shared.roomRepository.register {
        MockRoomRepository(initialState: .connecting)
    }
    return NavigationStack {
        LobbyView(action: .create(nickname: "Toi"), coordinator: RoomCoordinator())
    }
}

#Preview("Lobby — Failed") {
    Container.shared.roomRepository.register {
        MockRoomRepository(initialState: .failed(message: "Connexion impossible. Vérifie ton réseau."))
    }
    return NavigationStack {
        LobbyView(action: .create(nickname: "Toi"), coordinator: RoomCoordinator())
    }
}

#Preview("Lobby — Join (code XK9MQ2)") {
    Container.shared.roomRepository.register {
        MockRoomRepository(initialState: .ready(room: RoomMocks.sampleRoom(code: "XK9MQ2")))
    }
    return NavigationStack {
        LobbyView(
            action: .join(code: "XK9MQ2", nickname: "Inès"),
            coordinator: RoomCoordinator()
        )
    }
}
