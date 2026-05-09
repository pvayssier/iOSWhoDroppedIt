import Foundation

/// ViewModel du Home — gère pseudo et code à rejoindre.
///
/// V1 : pas d'auth, donc on persiste le pseudo en UserDefaults.
/// Quand on aura FeatureAuth, le pseudo viendra du UserSession.
@MainActor
@Observable
public final class HomeViewModel {
    private static let nicknameKey = "wdi.nickname"
    private static let defaultNickname = "Joueur"

    public var nickname: String {
        didSet { UserDefaults.standard.set(nickname, forKey: Self.nicknameKey) }
    }
    public var roomCode: String = ""

    public init() {
        let stored = UserDefaults.standard.string(forKey: Self.nicknameKey)
        self.nickname = (stored?.isEmpty == false ? stored! : Self.defaultNickname)
    }

    public var canCreate: Bool {
        sanitizedNickname.count >= 2
    }

    public var canJoin: Bool {
        canCreate && roomCode.trimmingCharacters(in: .whitespaces).count == 6
    }

    public var sanitizedNickname: String {
        nickname.trimmingCharacters(in: .whitespaces)
    }
}
