# Architecture

WhoDroppedIt is split between a thin app target and a local Swift package, `Modules/` (`WhoDroppedItKit`).
The app target only bootstraps the app (Firebase, dependency injection, root coordinator); everything else lives in the package.

## Modules

| Module | Role | Depends on |
| --- | --- | --- |
| `Core` | Errors (`AppError`), logging (`Log`), `Coordinator` protocol, shared models | — |
| `DesignSystem` | Tokens (colors, typography, spacing, radius), theme, reusable components | `Core` |
| `Networking` | `HTTPClient` (URLSession) and `SocketClient` (Socket.IO) | `Core` |
| `DI` | Factory container, backend environment (dev/prod) | `Core`, `Networking` |
| `FeatureHome` | Home, join room, rules, profile sheet | `Core`, `DesignSystem`, `Networking`, `DI` |
| `FeatureRoom` | Lobby, track search, preparation, room repository | `Core`, `DesignSystem`, `Networking`, `DI` |
| `FeatureGame` | Game, reveal, recap, audio player | `FeatureRoom` and the foundation modules |

`FeatureGame` depends on `FeatureRoom` on purpose: a game reads the same `RoomSession` and calls the same `RoomRepository` (vote, next round). They are two phases of one game cycle.

Preview targets (`FeatureHomePreviews`, `FeatureRoomPreviews`, `FeatureGamePreviews`) hold the SwiftUI previews and their mocks. They are not linked by the app.

## Feature layout

```
FeatureXxx/
├── Domain/                  Pure Swift, no UI and no networking
│   ├── Entities/            Sendable models
│   ├── Repositories/        Protocols used by use cases and view models
│   └── UseCases/            One business operation per file
├── Data/                    Translates the wire format into the domain
│   ├── DTOs/                Codable mirrors of the backend payloads
│   ├── Mappers/             DTO → entity
│   └── Repositories/        Implementations of the domain protocols
├── Presentation/
│   ├── Coordinator/         Route enum + @Observable coordinator
│   ├── Scenes/<Screen>/     View, ViewModel and Components/ per screen
│   └── XxxFeatureView.swift Public entry point of the feature
└── DI/
    └── Container+Xxx.swift  Factory registrations
```

### Rules

1. **Domain depends only on `Core`.** Never `import SwiftUI` in `Domain/`.
2. **Data implements the domain protocols**, never the other way around. DTOs don't leave `Data/`.
3. **View models get their dependencies from Factory** (`@Injected`), which lets tests register mocks.
4. **One public view per feature** (`XxxFeatureView`). Everything else stays `internal` when possible.
5. **Coordinators don't know each other.** They talk through closures (`onExit`, `onStartGame`, `onGameEnded`…) and the `AppCoordinator` wires them together.

## Real-time state

`SocketRoomRepository` owns a single `@Observable RoomSession`:

- **Outbound**: view models call repository methods (`createRoom`, `vote`, `nextRound`…), which emit Socket.IO events.
- **Inbound**: handlers registered in `SocketRoomRepository+Inbound.swift`, grouped by phase (lobby, preparation, game), update the session.
- **Views**: every view model reads from the session, so all screens re-render from the same state through Observation.

Game phases are modelled by `session.gameState`: `lobby → preparing → voting ⇄ revealing → ended`. `GameFeatureView` and `AppCoordinator` react to these transitions to navigate.

## Adding a feature

1. Create `Modules/Sources/FeatureXxx/` with the `Domain`, `Data`, `Presentation` and `DI` folders.
2. Add a `.target` and a `.testTarget` in `Modules/Package.swift` (copy an existing feature block).
3. Register the dependencies in `Container+Xxx.swift`.
4. Expose a public `XxxFeatureView`.
5. Route to it from `RootView` / `AppCoordinator`, or from an existing coordinator.
6. Add the test target to the `AllTests` scheme (see [CI.md](CI.md#adding-tests)).

## Backend environments

`AppEnvironment` (in `DI`) holds the HTTP and socket base URLs:

| Build | Backend |
| --- | --- |
| Release | Production (`https://whodroppedit.fly.dev`) |
| Debug | `http://localhost:3000` by default, or production with the **Dev / Prod** switch in the profile sheet |

The environment is resolved once at launch in `Container.shared.bootstrap(env:)`, before any view is built.
