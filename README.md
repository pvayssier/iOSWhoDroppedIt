# WhoDroppedIt — iOS

Party game musical : chacun ajoute des sons en secret, un extrait anonyme est
diffusé, et tout le monde vote pour démasquer qui a droppé le morceau.

App **SwiftUI · iOS 17+**, architecture modulaire (package SPM `WhoDroppedItKit`
+ Clean Architecture par feature), backend Node séparé.

- **Stack** : SwiftUI, Swift 5.10, Factory (DI), Socket.IO, Firebase Crashlytics, MusicKit.
- **Bundle id** : `com.paulvayssier.iOSWhoDroppedIt`
- **Backend** : projet séparé, écoute sur `http://localhost:3000` en dev.

---

## 🚀 Lancer le projet de zéro

Check-list complète pour passer d'un clone vierge à l'app qui tourne.

### Prérequis

- [ ] **macOS + Xcode** récent (Xcode 16+ / 26, `objectVersion = 77`, dossiers auto-synchronisés).
- [ ] Un **simulateur iOS 17+** installé (`xcrun simctl list devices available`).
- [ ] **Node.js + npm** (pour le backend), et le repo backend cloné à côté (`../WhoDroppedIt`).

### 1. Récupérer le projet

- [ ] Cloner le repo.
- [ ] Ouvrir **`iOSWhoDroppedIt.xcworkspace`** (⚠️ le `.xcworkspace`, pas le `.xcodeproj` seul).
- [ ] Laisser Xcode résoudre les packages SPM (Factory, Socket.IO, Firebase…).
      Premier resolve ~1 min. Le package local `Modules/` et les libraries app
      sont déjà liés dans le projet — rien à recâbler.
      → Si un package manque : **File → Packages → Reset Package Caches**.
      → Pour un recâblage manuel complet (nouveau projet), voir [SETUP.md](SETUP.md).

### 2. Configurer Firebase Crashlytics

Le `GoogleService-Info.plist` **n'est pas dans le repo** — à récupérer une fois.

- [ ] Console Firebase → app iOS `com.paulvayssier.iOSWhoDroppedIt` → activer **Crashlytics**.
- [ ] Télécharger `GoogleService-Info.plist` et le déposer dans
      **`iOSWhoDroppedIt/GoogleService-Info.plist`** (inclus automatiquement au bundle).
- ℹ️ Sans le plist, l'app démarre quand même : Crashlytics est simplement désactivé.
      Détails → [CI.md § Firebase Crashlytics](CI.md).

### 3. Capabilities (si MusicKit activé)

- [ ] **Signing & Capabilities → + Capability → MusicKit**.
- [ ] Info.plist → clé `NSAppleMusicUsageDescription` (texte d'usage Apple Music).
- [ ] Dev local en `http://` : Info.plist → autoriser les chargements arbitraires
      (à retirer avant la prod). Voir [SETUP.md § 3](SETUP.md).

### 4. Démarrer le backend

```bash
cd ../WhoDroppedIt
npm run infra:up      # infra locale (docker)
npm run start:dev     # serveur sur http://localhost:3000
```

L'app pointe par défaut sur `localhost:3000` (cf. `AppEnvironment.dev` dans
[`Modules/Sources/DI/AppEnvironment.swift`](Modules/Sources/DI/AppEnvironment.swift)).

### 5. Build & Run

- [ ] Sélectionner le scheme **`iOSWhoDroppedIt`** + un simulateur iPhone (iOS 17+).
- [ ] **⌘R**.

✅ L'app se lance sur la Home. Depuis là : créer/rejoindre une room, ou ouvrir
les **Règles du jeu**.

---

## Démarrage quotidien

```bash
# Terminal — backend
cd ../WhoDroppedIt && npm run infra:up && npm run start:dev

# Xcode — iOS
open iOSWhoDroppedIt.xcworkspace   # puis ⌘R
```

## Tests

```bash
./scripts/test.sh          # tests unitaires (comme la CI)
```

Swift Testing (`@Test`, `#expect`), dans le package `Modules/`. La CI les lance
à chaque PR — détails dans [CI.md](CI.md).

## Documentation

| Doc | Contenu |
| --- | --- |
| [SETUP.md](SETUP.md) | Câblage Xcode one-shot, architecture des features, ajouter une feature. |
| [CI.md](CI.md) | GitHub Actions, tests, Firebase Crashlytics, TestFlight (différé). |

## Structure

```
iOSWhoDroppedIt/           App target (entry point, RootView, Firebase)
Modules/                   Package SPM WhoDroppedItKit
├── Sources/
│   ├── Core/              Briques transverses (errors, logging, coordinator)
│   ├── DesignSystem/      Tokens (couleurs Light/Dark, typo, spacing) + composants DS
│   ├── Networking/        HTTP + Socket
│   ├── DI/                Factory containers + AppEnvironment
│   └── FeatureXxx/        Home · Room · Game · MusicKit (Clean Architecture)
└── Tests/                 Swift Testing
```

Chaque feature suit le découpage **Domain / Data / Presentation / DI** — règles
détaillées dans [SETUP.md § Structure des features](SETUP.md).
