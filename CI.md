# CI — Tests unitaires

Ce dépôt lance les **tests unitaires à chaque Pull Request** et à chaque push
sur `main`, via GitHub Actions. Aucun secret n'est requis : les tests tournent
sur simulateur iOS, sans signature de code.

## Ce qui se passe

- Workflow : [`.github/workflows/ci.yml`](.github/workflows/ci.yml) — job **`Unit tests`**.
- Déclencheurs : `pull_request` (toutes branches) + `push` sur `main`.
- Étapes : sélection d'Xcode (`latest-stable`), sélection dynamique d'un
  simulateur iPhone (le runtime iOS le plus récent du runner), puis :

  ```bash
  cd Modules
  xcodebuild test \
    -scheme AllTests \
    -destination "id=<simulateur>" \
    CODE_SIGNING_ALLOWED=NO | xcbeautify
  ```

- La branche `main` est **protégée** : une PR est obligatoire et le check
  `Unit tests` doit être vert pour merger.

## Lancer les tests en local

```bash
./scripts/test.sh
```

Ou directement (même commande que la CI) :

```bash
cd Modules
xcodebuild test -scheme AllTests \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=latest' \
  CODE_SIGNING_ALLOWED=NO
```

> Adapte le nom du simulateur à ce que tu as d'installé
> (`xcrun simctl list devices available`). `scripts/test.sh` le fait pour toi.

## Où vivent les tests

Les tests sont dans le **package SPM** (`Modules/`), pas dans un target de test
au niveau de l'app. Ils utilisent **Swift Testing** (`@Test`, `#expect`).

- **Un target de test par module** : `CoreTests`, `NetworkingTests`, `DITests`,
  `FeatureHomeTests`, `FeatureRoomTests`, `FeatureGameTests`, `FeatureMusicKitTests`
  (sous `Modules/Tests/<Module>Tests/`). Chacun fait `@testable import <Module>`.
- **Scheme partagé agrégateur** : `AllTests`
  (`Modules/.swiftpm/xcode/xcshareddata/xcschemes/AllTests.xcscheme`) — build +
  test de tous les targets ci-dessus, **sans** compiler l'app ni les cibles
  `Previews`. C'est lui que la CI et `scripts/test.sh` utilisent.
- On évite `swift test` : il compilerait tout le graphe, y compris les cibles
  `Previews` (cassées, cf. dernière section) → passer par le scheme.

Couverture actuelle : logique métier de chaque module — mappers/entités/use cases
(`FeatureRoom`), ViewModels avec dépendances Factory mockées (Lobby, Prep, Search,
Game, Reveal, Recap), validations (`HomeViewModel`), client HTTP (construction de
requête + mapping `AppError` via un `URLProtocol` stub), sélection d'environnement
dev/prod (`DI`). `DesignSystem` n'a pas de target de test : purement UI, aucun métier.

### Mocks & injection

Les ViewModels résolvent leurs dépendances via **Factory** (`@Injected`). En test,
on enregistre un mock **avant** d'instancier la VM :
`Container.shared.roomRepository.register { MockRoomRepository() }`
(cf. helpers `TestContainer` dans les dossiers `Support/`). Les mocks sont écrits
à la main — pas de lib de mock.

### Ajouter des tests

- Dans un module **existant** : ajoute un fichier dans `Modules/Tests/<Module>Tests/`.
  Rien d'autre — le target et le scheme `AllTests` les prennent automatiquement.
- Dans un **nouveau** module : ajoute un `.testTarget(...)` dans
  `Modules/Package.swift`, crée le dossier `Modules/Tests/<Module>Tests/`, puis
  ajoute la cible aux actions *Build* **et** *Test* du scheme `AllTests`
  (éditer `AllTests.xcscheme` ou via Xcode : *Product → Scheme → Edit Scheme*),
  et committe le `.xcscheme`.

## Firebase Crashlytics

Le reporting de crash utilise **Firebase Crashlytics** (Crashlytics seul, pas
d'Analytics). Intégré **au niveau de la cible app uniquement** (package SPM `firebase-ios-sdk`
ajouté au `.xcodeproj`, produit `FirebaseCrashlytics`). Le package `Modules/` ne dépend
PAS de Firebase → **la CI n'est pas impactée** (elle ne compile que le package).

`FirebaseApp.configure()` est appelé au démarrage dans
[`iOSWhoDroppedItApp.swift`](iOSWhoDroppedIt/iOSWhoDroppedItApp.swift), **gardé** par la
présence du `GoogleService-Info.plist` (une app clonée sans le plist démarre quand même,
Crashlytics simplement désactivé).

### Activer Crashlytics (une fois)

1. Console Firebase → projet → ajouter une app iOS, bundle `com.paulvayssier.iOSWhoDroppedIt`
   → activer **Crashlytics** → télécharger `GoogleService-Info.plist`.
2. Déposer le fichier dans `iOSWhoDroppedIt/GoogleService-Info.plist`. Le dossier étant
   auto-synchronisé (Xcode 26), il est **inclus automatiquement** dans le bundle — rien à
   configurer dans le projet.
3. Le fichier est committé (repo privé). Si le repo devient public un jour, l'ajouter au
   `.gitignore`.

### Vérifier qu'un crash remonte

Ajoute temporairement un déclencheur de crash (ex. un bouton appelant `fatalError("test crash")`),
lance l'app sur simulateur/appareil **sans le debugger Xcode attaché** (sinon le debugger
intercepte le crash), fais crasher, **relance** l'app (le rapport part au lancement suivant),
puis vérifie dans **Firebase console → Crashlytics** (quelques minutes). Retire le déclencheur ensuite.

### À faire avant TestFlight / Release

- **Upload des dSYM** : ajouter une build phase run-script Crashlytics sur la cible app
  (`"${BUILD_DIR%/Build/*}/SourcePackages/checkouts/firebase-ios-sdk/Crashlytics/run"` +
  input files), sinon les crashs des builds Release/archive ne seront pas symbolisés.
  Peut nécessiter `ENABLE_USER_SCRIPT_SANDBOXING = NO`. Non fait ici (TestFlight différé).
- **`PrivacyInfo.xcprivacy`** au niveau app : requis pour la soumission App Store
  (Crashlytics collecte des « Crash Data » + utilise des API à raison requise).

## Hors périmètre (pour plus tard)

Le déploiement **TestFlight** (Fastlane `match` + `beta`, App Store Connect API
Key, workflow de déploiement) n'est **pas** mis en place : il nécessite un compte
Apple Developer payant. La base actuelle (scheme partagé + CI) est prête à
l'accueillir sans refonte. Voir le plan d'origine pour la marche à suivre.

## Note — cibles `Previews` non compilables

Les cibles de preview du package (ex. `Modules/Sources/FeatureRoom/Previews/LobbyPreview.swift`)
ont des **erreurs de compilation préexistantes** (`trackCount` en setter
inaccessible, init `@MainActor` appelé hors contexte). Elles ne sont pas exposées
en produits, donc n'affectent ni l'app ni la CI (le scheme `CoreTests` ne les
compile pas), mais elles cassent un build complet du package (`swift build`) et
les previews Xcode de ces fichiers. À corriger séparément si tu utilises le canvas.
