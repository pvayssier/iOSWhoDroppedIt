# WhoDroppedIt 🎧

[![CI](https://github.com/pvayssier/iOSWhoDroppedIt/actions/workflows/ci.yml/badge.svg)](https://github.com/pvayssier/iOSWhoDroppedIt/actions/workflows/ci.yml)
![Swift](https://img.shields.io/badge/Swift-6.2-orange)
![iOS](https://img.shields.io/badge/iOS-17%2B-blue)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-informational)

**WhoDroppedIt** is a real-time multiplayer music party game for iOS.
Every player secretly picks a few songs, the app plays them anonymously, and everyone votes to guess who dropped each track.

> The app UI is in French. The code, docs and commits are in English.

---

## Features

- **Rooms with a 6-character code**: create a room or join a friend's room in a few taps.
- **Real-time lobby**: players joining, leaving and getting ready show up live (Socket.IO).
- **Host settings**: the host chooses how many tracks each player can drop (1 to 5).
- **Secret track picking**: debounced search with suggestions; tracks already picked by someone else are greyed out.
- **Anonymous rounds**: a 30-second preview plays, and every player votes for the suspected dropper before the timer ends.
- **Reveal**: an animated card flip shows the real dropper with the album cover, plus a live scoreboard with point deltas.
- **Final recap**: a podium and final standings, with a **Replay** button that brings the same group back to a new lobby.
- **Polish**: animated splash screen, light/dark/system theme picker, custom design system, rules carousel.
- **Debug tooling**: in debug builds, a switch toggles between the local and production backend.
- **Crash reporting** with Firebase Crashlytics (optional, see [Getting started](#getting-started)).

## Screenshots

<!-- Add your captures to docs/screenshots/ with these file names. -->

| Home | Lobby | Track search | Vote | Reveal | Recap |
|:---:|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="160"> | <img src="docs/screenshots/lobby.png" width="160"> | <img src="docs/screenshots/search.png" width="160"> | <img src="docs/screenshots/vote.png" width="160"> | <img src="docs/screenshots/reveal.png" width="160"> | <img src="docs/screenshots/recap.png" width="160"> |

### Demo

<!-- A 20 to 30 second GIF of a full round works best. -->
<p align="center">
  <img src="docs/demo.gif" width="280" alt="WhoDroppedIt demo">
</p>

## Tech stack

| Area | Choice |
| --- | --- |
| UI | SwiftUI, Observation (`@Observable`), custom design system |
| Architecture | Clean Architecture per feature, Coordinators, local SwiftPM package with one module per layer/feature |
| Concurrency | Swift Concurrency (`async/await`, `@MainActor`, `Task` cancellation) |
| Networking | `URLSession` HTTP client, [Socket.IO](https://github.com/socketio/socket.io-client-swift) for real-time events |
| Dependency injection | [Factory](https://github.com/hmlongco/Factory) |
| Audio | `AVFoundation` (`AVPlayer` for 30-second previews) |
| Logging | `OSLog` |
| Crash reporting | Firebase Crashlytics |
| Tests | Swift Testing (`@Test`, `#expect`), hand-written mocks, `URLProtocol` stubs |
| Quality | SwiftLint, GitHub Actions (build + tests on every push) |
| Backend | NestJS + Socket.IO, deployed on Fly.io ([separate repository](https://github.com/pvayssier/whodroppedit-back)) |

## Architecture

The app target is a thin shell (entry point, root coordinator, Firebase).
All the code lives in the local Swift package `Modules/` (`WhoDroppedItKit`), split into modules with explicit dependencies:

```mermaid
graph TD
    App["App target<br/>AppCoordinator · RootView"]

    subgraph Features
        Home[FeatureHome]
        Room[FeatureRoom]
        Game[FeatureGame]
    end

    subgraph Foundation
        DS[DesignSystem]
        DI["DI (Factory)"]
        Net["Networking<br/>HTTP · Socket.IO"]
        Core["Core<br/>errors · logging · coordinator"]
    end

    App --> Home & Room & Game
    Game --> Room
    Home & Room & Game --> DS & DI
    DI --> Net
    Net --> Core
    DS --> Core
```

Each feature follows the same layering:

```mermaid
graph LR
    subgraph Presentation
        V[SwiftUI View] --> VM["ViewModel<br/>@Observable @MainActor"]
        C[Coordinator]
    end
    subgraph Domain
        UC[Use cases]
        R[Repository protocols]
        E[Entities · RoomSession]
    end
    subgraph Data
        Impl[SocketRoomRepository<br/>HTTPMusicSearchRepository]
        DTO[DTOs + Mappers]
    end

    VM --> UC --> R
    VM --> R
    Impl -. implements .-> R
    Impl --> DTO
    Impl -- server events --> E
    E -- observed by --> VM
```

**Key decisions**

- **A single source of truth for the game state.** Server events update one `@Observable RoomSession`. Every screen (lobby, prep, game, reveal) observes it, so there are no streams to fan out and the screens can't get out of sync.
- **Navigation through coordinators.** View models never navigate: they emit intents, and coordinators communicate through closures (`onExit`, `onStartGame`…). Features don't depend on each other's navigation.
- **Domain is pure Swift.** No SwiftUI and no networking in `Domain/`. `Data/` implements the domain protocols, and DTOs never leak past the mappers.
- **Testable by construction.** Dependencies are resolved through Factory, so tests register mocks before creating a view model.

More details in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Project structure

```
iOSWhoDroppedIt/            App target: entry point, AppCoordinator, RootView
Modules/                    Swift package WhoDroppedItKit
├── Sources/
│   ├── Core/               Errors, logging, coordinator protocol, shared models
│   ├── DesignSystem/       Tokens (colors, typography, spacing), theme, components
│   ├── Networking/         HTTP client and Socket.IO wrapper
│   ├── DI/                 Factory container and backend environment
│   ├── FeatureHome/        Home, join room, rules, profile sheet
│   ├── FeatureRoom/        Lobby, track search, preparation, room repository
│   └── FeatureGame/        Game, reveal, recap, audio player
└── Tests/                  One Swift Testing target per module
docs/                       Architecture and CI guides
scripts/                   Test, lint and simulator helper scripts
```

## Getting started

### Requirements

- Xcode 26 or later (Swift 6.2 toolchain, Swift 5 language mode)
- An iOS 17+ simulator
- Optional: Node.js and Docker to run the backend locally

### Run the app

```bash
git clone https://github.com/pvayssier/iOSWhoDroppedIt.git
cd iOSWhoDroppedIt
open iOSWhoDroppedIt.xcworkspace
```

Select the `iOSWhoDroppedIt` scheme and an iPhone simulator, then press **⌘R**.
Xcode resolves the Swift packages on the first build.

**Backend.** Release builds use the production backend on Fly.io. Debug builds use `http://localhost:3000` by default: open the profile sheet on the home screen and switch **Dev / Prod** to use the production backend without running the server.

**Firebase (optional).** `GoogleService-Info.plist` is not committed. Without it the app runs normally and Crashlytics is simply disabled. To turn it on, download the file from your Firebase project and drop it in `iOSWhoDroppedIt/`.

### Run the tests and the linter

```bash
./scripts/test.sh
```

```bash
./scripts/lint.sh
```

`test.sh` picks the newest available iPhone simulator and runs the `AllTests` scheme, exactly like the CI. `lint.sh` needs SwiftLint (`brew install swiftlint`). See [docs/CI.md](docs/CI.md).

## Roadmap

- [ ] Reconnect to an ongoing game after the app goes to the background
- [ ] English localization (String Catalog)
- [ ] Accessibility pass (VoiceOver labels, Dynamic Type on game screens)
- [ ] Swift 6 language mode with strict concurrency checking
- [ ] Snapshot tests for the design system components
- [ ] Player stats and game history
- [ ] TestFlight distribution through GitHub Actions

## What I learned

- **Modularizing with SwiftPM.** Splitting the app into a local package with one module per layer makes dependencies explicit: the compiler refuses a `FeatureHome → FeatureGame` import instead of a code review catching it.
- **Keeping real-time state in one place.** I first exposed server events as `AsyncStream`s, then switched to a single `@Observable` session updated by the socket. That removed a whole class of "screen A saw the event, screen B didn't" bugs.
- **SwiftUI lifecycle traps.** `onAppear` fires again when a pushed screen is popped. Without a guard, the lobby created a second room on the server. Side effects tied to view lifecycle have to be idempotent.
- **Cancellation is not an error.** A debounced search cancels in-flight requests, and mapping `URLError.cancelled` to a network error showed "connection failed" on every keystroke.
- **Actor isolation.** Getting `@MainActor` view models, `Sendable` models and protocol conformances right, and fixing the warnings that become errors in Swift 6.
- **Testing view models without a server.** Factory registrations, hand-written repository mocks and `URLProtocol` stubs make the business logic testable in milliseconds, and the CI runs it on every push.
