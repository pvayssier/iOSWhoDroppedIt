//
//  iOSWhoDroppedItApp.swift
//  iOSWhoDroppedIt
//

import SwiftUI
import os

import Factory
import Atlantis
import FirebaseCore

import Core
import DI

@main
struct iOSWhoDroppedItApp: App {
    // Le coordinator root vit aussi longtemps que l'app — détenu par App.
    @State private var appCoordinator: AppCoordinator

    init() {
        // Crash reporting : configure Firebase le plus tôt possible, uniquement
        // si le GoogleService-Info.plist est présent (évite un crash au lancement
        // sur un clone sans le fichier — ex. CI/collègue). Crashlytics capture
        // ensuite automatiquement les crashs non gérés.
        if Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist") != nil {
            FirebaseApp.configure()
        } else {
            Log.app.warning("GoogleService-Info.plist absent — Firebase Crashlytics désactivé")
        }

        // Bootstrap DI : on fige l'environnement (URLs back) AVANT que toute
        // View ne soit construite. Tout @Injected qui résoudra plus tard
        // utilisera ces valeurs.
        Container.shared.bootstrap(env: .resolved)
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
