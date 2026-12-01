import Testing
import Foundation
@testable import FeatureRoom

@MainActor
@Suite("Room use cases")
struct RoomUseCaseTests {

    @Test("CreateRoom connects then creates the room with the nickname")
    func createRoomFlow() async throws {
        let mock = MockRoomRepository()
        let useCase = CreateRoomUseCaseImpl(repository: mock)

        try await useCase.execute(nickname: "Bob")

        #expect(mock.connectCount == 1)
        #expect(mock.createdNicknames == ["Bob"])
    }

    @Test("JoinRoom connects then joins with the code and nickname")
    func joinRoomFlow() async throws {
        let mock = MockRoomRepository()
        let useCase = JoinRoomUseCaseImpl(repository: mock)

        try await useCase.execute(input: JoinRoomInput(code: "ABC123", nickname: "Alice"))

        #expect(mock.connectCount == 1)
        #expect(mock.joined.count == 1)
        #expect(mock.joined.first?.code == "ABC123")
        #expect(mock.joined.first?.nickname == "Alice")
    }

    @Test("CreateRoom propagates repository errors")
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

enum AppErrorStub: Error, Equatable { case boom }
