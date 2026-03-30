import Foundation
import Core

public struct JoinRoomInput: Sendable {
    public let code: String
    public let nickname: String

    public init(code: String, nickname: String) {
        self.code = code
        self.nickname = nickname
    }
}

public protocol JoinRoomUseCase: Sendable {
    func execute(input: JoinRoomInput) async throws
}

@MainActor
public final class JoinRoomUseCaseImpl: JoinRoomUseCase {
    private let repository: RoomRepository

    public init(repository: RoomRepository) {
        self.repository = repository
    }

    public func execute(input: JoinRoomInput) async throws {
        await repository.connect()
        try await repository.joinRoom(code: input.code, nickname: input.nickname)
    }
}
