import Testing
import Foundation
@testable import FeatureHome

@MainActor
@Suite("HomeViewModel", .serialized)
struct HomeViewModelTests {

    private static let nicknameKey = "wdi.nickname"

    private func withCleanNickname(_ body: () -> Void) {
        let original = UserDefaults.standard.string(forKey: Self.nicknameKey)
        defer { UserDefaults.standard.set(original, forKey: Self.nicknameKey) }
        body()
    }

    // MARK: - sanitizedNickname

    @Test("sanitizedNickname trims surrounding whitespace")
    func sanitizesNickname() {
        withCleanNickname {
            let vm = HomeViewModel()
            vm.nickname = "  Bob  "
            #expect(vm.sanitizedNickname == "Bob")
        }
    }

    // MARK: - canCreate

    @Test("canCreate requires at least 2 meaningful characters")
    func canCreateThreshold() {
        withCleanNickname {
            let vm = HomeViewModel()

            vm.nickname = "A"
            #expect(vm.canCreate == false)

            vm.nickname = " A "
            #expect(vm.canCreate == false)

            vm.nickname = "Al"
            #expect(vm.canCreate == true)

            vm.nickname = "  Bob "
            #expect(vm.canCreate == true)
        }
    }

    // MARK: - canJoin

    @Test("canJoin requires a valid nickname and a 6-character code")
    func canJoinRequiresValidNicknameAndCode() {
        withCleanNickname {
            let vm = HomeViewModel()
            vm.nickname = "Bob"

            vm.roomCode = "ABC123"
            #expect(vm.canJoin == true)

            vm.roomCode = "ABC12"
            #expect(vm.canJoin == false)

            vm.roomCode = "  ABC123  "
            #expect(vm.canJoin == true)
        }
    }

    @Test("An invalid nickname blocks canJoin even with a valid code")
    func canJoinBlockedByInvalidNickname() {
        withCleanNickname {
            let vm = HomeViewModel()
            vm.nickname = "A"
            vm.roomCode = "ABC123"
            #expect(vm.canJoin == false)
        }
    }
}
