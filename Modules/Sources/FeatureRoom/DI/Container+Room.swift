import Factory
import Networking
import DI

public extension Container {
    var roomRepository: Factory<RoomRepository> {
        self { @MainActor in
            SocketRoomRepository(socket: self.socketClient())
        }
        .singleton
    }

    var musicSearchRepository: Factory<MusicSearchRepository> {
        self {
            HTTPMusicSearchRepository(http: self.httpClient())
        }
        .singleton
    }
}
