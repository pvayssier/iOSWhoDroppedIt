import Testing
import Foundation
@testable import FeatureRoom

@MainActor
@Suite("Room use cases")
struct RoomUseCaseTests {

    @Test("CreateRoom : connect puis createRoom avec le pseudo")
    func createRoomFlow() async throws {
        let mock = MockRoomRepository()
        let useCase = CreateRoomUseCaseImpl(repository: mock)

        try await useCase.execute(nickname: "Bob")

        #expect(mock.connectCount == 1)
        #expect(mock.createdNicknames == ["Bob"])
    }

    @Test("JoinRoom : connect puis joinRoom avec code + pseudo")
    func joinRoomFlow() async throws {
        let mock = MockRoomRepository()
        let useCase = JoinRoomUseCaseImpl(repository: mock)

        try await useCase.execute(input: JoinRoomInput(code: "ABC123", nickname: "Alice"))

        #expect(mock.connectCount == 1)
        #expect(mock.joined.count == 1)
        #expect(mock.joined.first?.code == "ABC123")
        #expect(mock.joined.first?.nickname == "Alice")
    }

    @Test("CreateRoom propage l'erreur du repository")
    func createRoomPropagatesError() async {
        let mock = MockRoomRepository()
        mock.errorToThrow = AppErrorStub.boom
        let useCase = CreateRoomUseCaseImpl(repository: mock)

        await #expect(throws: AppErrorStub.boom) {
            try await useCase.execute(nickname: "Bob")
        }
        #expect(mock.createdNicknames.isEmpty)
    }
}

/// Erreur locale pour vérifier la propagation (indépendante d'AppError).
enum AppErrorStub: Error, Equatable { case boom }
