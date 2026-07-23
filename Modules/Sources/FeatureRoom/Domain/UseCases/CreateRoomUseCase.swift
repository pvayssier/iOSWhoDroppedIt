import Foundation
import Core

/// Use case kept pour les tests/réutilisation future.
/// LobbyViewModel injecte directement le repository pour simplifier le flow V1.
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
