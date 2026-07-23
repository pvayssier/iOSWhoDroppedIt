//
//  iOSWhoDroppedItApp.swift
//  iOSWhoDroppedIt
//

import SwiftUI

import Factory
import Atlantis

import DI

@main
struct iOSWhoDroppedItApp: App {
    // Le coordinator root vit aussi longtemps que l'app — détenu par App.
    @State private var appCoordinator: AppCoordinator

    init() {
        // Bootstrap DI : on fige l'environnement (URLs back) AVANT que toute
        // View ne soit construite. Tout @Injected qui résoudra plus tard
        // utilisera ces valeurs.
        Container.shared.bootstrap(env: .dev)
        #if DEBUG
        Atlantis.start(hostName: "macbookpropol-2.local.")
        #endif

        self._appCoordinator = State(initialValue: AppCoordinator())
    }

    var body: some Scene {
        WindowGroup {
            RootView(coordinator: appCoordinator)
        }
    }
}
