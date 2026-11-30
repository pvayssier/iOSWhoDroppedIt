import Foundation
import FeatureRoom

public struct RevealedPlayer: Identifiable, Equatable, Sendable {
    public let player: Player
    public let index: Int
    public let isDropper: Bool
    public let wasWronglyAccused: Bool

    public var id: String { player.id }
}
