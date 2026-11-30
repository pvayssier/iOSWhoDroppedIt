import Foundation
import Factory
import Networking

public extension Container {
    var httpClient: Factory<HTTPClient> {
        self {
            let env = self.appEnvironment()
            return URLSessionHTTPClient(baseURL: env.apiBaseURL)
        }
        .singleton
    }

    var socketClient: Factory<SocketClient> {
        self {
            let env = self.appEnvironment()
            return LiveSocketClient(baseURL: env.socketBaseURL, log: false)
        }
        .singleton
    }

    internal var appEnvironment: Factory<AppEnvironment> {
        self { fatalError("AppEnvironment not bootstrapped — call Container.shared.bootstrap(env:) in @main") }
            .singleton
    }
}

public extension Container {
    func bootstrap(env: AppEnvironment) {
        appEnvironment.register { env }
    }
}
