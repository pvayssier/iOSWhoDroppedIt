import Foundation

/// Action métier que le Lobby doit exécuter à son apparition.
public enum LobbyAction: Hashable, Sendable {
    case create(nickname: String)
    case join(code: String, nickname: String)
    /// Cas Replay : la session est DÉJÀ pré-remplie par le handler
    /// `room:replayReady` côté Repository. Le Lobby n'a aucun emit à faire,
    /// juste à se rendre tel quel.
    case replay
}
