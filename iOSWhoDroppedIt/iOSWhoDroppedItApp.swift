import SwiftUI
import os

import Factory
import Atlantis
import FirebaseCore

import Core
import DI

@main
struct iOSWhoDroppedItApp: App {
    @State private var appCoordinator: AppCoordinator

    init() {
        // GoogleService-Info.plist is not versioned: Crashlytics is simply off without it.
        if Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist") != nil {
            FirebaseApp.configure()
        } else {
            Log.app.warning("GoogleService-Info.plist absent — Firebase Crashlytics désactivé")
        }

        Container.shared.bootstrap(env: .resolved)
        #if DEBUG
        Atlantis.start()
        #endif

        self._appCoordinator = State(initialValue: AppCoordinator())
    }

    var body: some Scene {
        WindowGroup {
            RootView(coordinator: appCoordinator)
        }
    }
}
