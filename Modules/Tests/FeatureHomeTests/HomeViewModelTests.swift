import Testing
import Foundation
@testable import FeatureHome

/// Logique de validation d'entrée du Home (activation des CTA créer/rejoindre).
/// `.serialized` + snapshot de la clé UserDefaults car le VM persiste le pseudo.
@MainActor
@Suite("HomeViewModel", .serialized)
struct HomeViewModelTests {

    private static let nicknameKey = "wdi.nickname"

    /// Restaure la valeur persistée après un test qui a modifié le pseudo.
    private func withCleanNickname(_ body: () -> Void) {
        let original = UserDefaults.standard.string(forKey: Self.nicknameKey)
        defer { UserDefaults.standard.set(original, forKey: Self.nicknameKey) }
        body()
    }

    // MARK: - sanitizedNickname

    @Test("sanitizedNickname retire les espaces de bord")
    func sanitizesNickname() {
        withCleanNickname {
            let vm = HomeViewModel()
            vm.nickname = "  Bob  "
            #expect(vm.sanitizedNickname == "Bob")
        }
    }

    // MARK: - canCreate

    @Test("canCreate exige au moins 2 caractères significatifs")
    func canCreateThreshold() {
        withCleanNickname {
            let vm = HomeViewModel()

            vm.nickname = "A"
            #expect(vm.canCreate == false)

            vm.nickname = " A "          // 1 char utile → refusé
            #expect(vm.canCreate == false)

            vm.nickname = "Al"
            #expect(vm.canCreate == true)

            vm.nickname = "  Bob "
            #expect(vm.canCreate == true)
        }
    }

    // MARK: - canJoin

    @Test("canJoin exige un pseudo valide ET un code de 6 caractères")
    func canJoinRequiresValidNicknameAndCode() {
        withCleanNickname {
            let vm = HomeViewModel()
            vm.nickname = "Bob"

            vm.roomCode = "ABC123"
            #expect(vm.canJoin == true)

            vm.roomCode = "ABC12"        // 5 chars → refusé
            #expect(vm.canJoin == false)

            vm.roomCode = "  ABC123  "   // trim → 6 chars → accepté
            #expect(vm.canJoin == true)
        }
    }

    @Test("Un pseudo invalide bloque canJoin même avec un bon code")
    func canJoinBlockedByInvalidNickname() {
        withCleanNickname {
            let vm = HomeViewModel()
            vm.nickname = "A"
            vm.roomCode = "ABC123"
            #expect(vm.canJoin == false)
        }
    }
}
