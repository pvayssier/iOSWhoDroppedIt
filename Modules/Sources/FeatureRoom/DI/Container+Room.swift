import Factory
import Networking
import DI

public extension Container {
    var roomRepository: Factory<RoomRepository> {
        self { @MainActor in
            SocketRoomRepository(socket: self.socketClient())
        }
        // Singleton : la connexion socket + la session sont partagées entre
        // toutes les ViewModels qui en dépendent (Lobby, Search, Game).
        .singleton
    }

    var musicSearchRepository: Factory<MusicSearchRepository> {
        self {
            HTTPMusicSearchRepository(http: self.httpClient())
        }
        .singleton
    }
}
