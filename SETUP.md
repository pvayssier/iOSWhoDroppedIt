# WhoDroppedIt iOS — Setup

## Étapes Xcode (à faire UNE fois, manuellement)

Ces étapes ne peuvent pas être scriptées proprement sans casser le format
binaire du `.pbxproj` — Xcode les gère lui-même en 2 minutes.

### 1. Lier le package SPM local

1. Ouvre `iOSWhoDroppedIt.xcworkspace` (PAS le `.xcodeproj` seul).
2. **File → Add Package Dependencies…**
3. En bas à gauche : **Add Local…**
4. Sélectionne le dossier `Modules/` à la racine du projet.
5. Valide — Xcode va résoudre Factory + Socket.IO automatiquement (premier
   resolve ~30s).

### 2. Ajouter les libraries au target app

1. Sélectionne le projet `iOSWhoDroppedIt` dans le navigator.
2. Onglet **General** du target `iOSWhoDroppedIt`.
3. Section **Frameworks, Libraries, and Embedded Content** → **+**.
4. Coche dans l'ordre :
   - `Core`
   - `DesignSystem`
   - `Networking`
   - `DI`
   - `FeatureHome`
   - `FeatureRoom`
   - `FeatureGame`
   - `FeatureMusicKit` (si tu veux MusicKit activé)

### 3. Capabilities & Info.plist

- **MusicKit** (si activé) :
  - Onglet **Signing & Capabilities** → **+ Capability** → **MusicKit**.
  - Dans Info.plist : ajouter la clé `NSAppleMusicUsageDescription` avec un
    texte du genre `WhoDroppedIt utilise Apple Music pour rechercher des sons.`.
- **App Transport Security** (dev local sur http://) :
  - Info.plist → `App Transport Security Settings` → `Allow Arbitrary Loads in
    Web Content` = YES (uniquement le temps du dev — à retirer en prod).

### 4. Premier build

```
⌘B
```

Si Factory ou Socket.IO ne sont pas trouvés : `File → Packages → Reset
Package Caches` puis rebuild.

---

## Démarrage quotidien

```bash
# Terminal 1 — backend
cd ../WhoDroppedIt
npm run infra:up
npm run start:dev

# Terminal 2 / Xcode — iOS
open iOSWhoDroppedIt.xcworkspace
# ⌘R sur un simulateur iPhone 15+ (iOS 17+)
```

L'app pointe par défaut sur `http://localhost:3000` (cf. `AppEnvironment.dev`
dans `Modules/Sources/DI/AppEnvironment.swift`).

---

## Structure des features (Clean Architecture)

Chaque feature suit le même découpage en 3 couches :

```
FeatureXxx/
├── Domain/                  ← pure Swift, aucune dépendance UI/réseau
│   ├── Entities/            ← structs Sendable, le métier "vrai"
│   ├── Repositories/        ← protocoles consommés par les UseCases
│   └── UseCases/            ← une opération métier = un fichier
├── Data/                    ← traduit le wire vers le Domain
│   ├── DTOs/                ← Codable miroirs du backend
│   ├── Mappers/             ← DTO ↔ Entity
│   └── Repositories/        ← implémentations des protocoles Domain
├── Presentation/            ← SwiftUI + ViewModels + Coordinator
│   ├── Coordinator/         ← Routes enum + Coordinator class @Observable
│   ├── ViewModels/          ← @Observable, @MainActor
│   ├── Views/               ← Views internes
│   └── XxxFeatureView.swift ← seul point public (entry point)
└── DI/
    └── Container+Xxx.swift  ← enregistrement Factory
```

### Règles d'or

1. **Domain ne dépend de RIEN d'autre que Core**. Pas d'`import SwiftUI` jamais.
2. **Data implémente les protocols du Domain**. Pas l'inverse.
3. **Presentation injecte les UseCases via Factory**, jamais en `init` direct.
4. **Une seule View publique par feature** (`XxxFeatureView`) — le reste est `internal`.
5. **Les Coordinators ne dépendent pas l'un de l'autre**. Ils communiquent via
   closures `onExit`, `onStartGame`, etc. — Inversion of Control.

---

## Ajouter une nouvelle feature

1. Créer le dossier `Modules/Sources/FeatureXxx/` avec les 4 sous-dossiers.
2. Ajouter le target dans `Modules/Package.swift` (copier le bloc d'un feature
   existant).
3. Créer `Container+Xxx.swift` pour enregistrer ses dépendances.
4. Exposer `XxxFeatureView` publique.
5. L'ajouter à `RootView` si c'est un écran racine, ou comme route dans un
   coordinator existant.

---

## Tests

Framework : Swift Testing (`@Test`, `#expect`).

Lancer : `⌘U` depuis Xcode, ou `swift test` depuis le dossier `Modules/`.

Exemple dans `Tests/CoreTests/AppErrorTests.swift`.
