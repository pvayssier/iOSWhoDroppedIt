import Foundation

public struct DSPlayerCardData: Equatable, Sendable {
    public let initials: String
    public let name: String
    public let hue: Double
    public let isReady: Bool
    public let isYou: Bool

    public init(initials: String, name: String, hue: Double, isReady: Bool = false, isYou: Bool = false) {
        self.initials = initials
        self.name = name
        self.hue = hue
        self.isReady = isReady
        self.isYou = isYou
    }
}

public enum DSPlayerCardState: Equatable, Sendable {
    case idle
    case selected
    case host
}

public enum DSPlayerCardBadge: Equatable, Sendable {
    case correct
    case wrong
}
