import Foundation

public enum LobbyAction: Hashable, Sendable {
    case create(nickname: String)
    case join(code: String, nickname: String)
    case replay
}
