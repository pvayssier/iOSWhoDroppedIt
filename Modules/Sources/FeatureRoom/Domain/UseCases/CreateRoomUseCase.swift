import Foundation
import Core

public protocol CreateRoomUseCase: Sendable {
    func execute(nickname: String) async throws
}

@MainActor
public final class CreateRoomUseCaseImpl: CreateRoomUseCase {
    private let repository: RoomRepository

    public init(repository: RoomRepository) {
        self.repository = repository
    }

    public func execute(nickname: String) async throws {
        await repository.connect()
        try await repository.createRoom(nickname: nickname)
    }
}
