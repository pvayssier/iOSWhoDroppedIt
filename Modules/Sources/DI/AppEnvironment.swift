import Foundation

public struct AppEnvironment: Sendable {
    public let apiBaseURL: URL
    public let socketBaseURL: URL

    public init(apiBaseURL: URL, socketBaseURL: URL) {
        self.apiBaseURL = apiBaseURL
        self.socketBaseURL = socketBaseURL
    }

    public static let dev = AppEnvironment(
        apiBaseURL: URL(string: "http://localhost:3000")!,
        socketBaseURL: URL(string: "http://localhost:3000")!
    )

    public static let prod = AppEnvironment(
        apiBaseURL: URL(string: "https://whodroppedit.fly.dev")!,
        socketBaseURL: URL(string: "https://whodroppedit.fly.dev")!
    )

    public static var resolved: AppEnvironment {
        #if DEBUG
        return DebugBackend.useProduction ? .prod : .dev
        #else
        return .prod
        #endif
    }
}

#if DEBUG
public enum DebugBackend {
    private static let key = "debug.useProductionBackend"

    public static var useProduction: Bool {
        get { UserDefaults.standard.bool(forKey: key) }
        set { UserDefaults.standard.set(newValue, forKey: key) }
    }
}
#endif
