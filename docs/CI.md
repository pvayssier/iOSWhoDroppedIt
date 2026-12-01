# Continuous integration and tests

## Tests

The tests live in the Swift package (`Modules/Tests/`) and use **Swift Testing** (`@Test`, `#expect`).

- **One test target per module**: `CoreTests`, `NetworkingTests`, `DITests`, `FeatureHomeTests`, `FeatureRoomTests`, `FeatureGameTests`. Each one uses `@testable import <Module>`.
- **Shared `AllTests` scheme** (`Modules/.swiftpm/xcode/xcshareddata/xcschemes/AllTests.xcscheme`): builds and runs every test target without building the app or the preview targets. The CI and `scripts/test.sh` use it.

Coverage focuses on business logic:

- **Domain and data**: entities, mappers, use cases (`FeatureRoom`)
- **View models**: lobby, preparation, search, game, reveal, recap, home, with Factory dependencies replaced by mocks
- **Networking**: request building and `AppError` mapping, through a `URLProtocol` stub
- **DI**: dev/prod environment selection

`DesignSystem` has no test target: it only contains UI.

### Mocks and injection

View models resolve their dependencies through **Factory** (`@Injected`). A test registers a mock **before** creating the view model:

```swift
Container.shared.roomRepository.register { MockRoomRepository() }
```

The `TestContainer` helpers in each `Support/` folder wrap this. Mocks are hand-written, with no mocking library.

### Running the tests locally

```bash
./scripts/test.sh
```

Or the same command as the CI:

```bash
cd Modules
xcodebuild test -scheme AllTests \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=latest' \
  CODE_SIGNING_ALLOWED=NO
```

Change the simulator name to one you have installed (`xcrun simctl list devices available`). `scripts/test.sh` picks one for you.

Avoid `swift test`: it builds the whole package graph, including the preview targets. Use the scheme instead.

### Adding tests

- **Existing module**: add a file in `Modules/Tests/<Module>Tests/`. The test target and the `AllTests` scheme pick it up automatically.
- **New module**: add a `.testTarget` in `Modules/Package.swift`, create `Modules/Tests/<Module>Tests/`, then add the target to the *Build* and *Test* actions of the `AllTests` scheme (*Product → Scheme → Edit Scheme* in Xcode) and commit the `.xcscheme`.

## GitHub Actions

Workflow: [`.github/workflows/ci.yml`](../.github/workflows/ci.yml), triggered on every push and pull request.
No secret is needed: everything runs on an iOS simulator without code signing.

| Job | Runner | What it does |
| --- | --- | --- |
| **Lint** | Ubuntu, official SwiftLint image | `swiftlint lint --strict` with the repository [`.swiftlint.yml`](../.swiftlint.yml) |
| **Build app** | macOS | Builds the `iOSWhoDroppedIt` scheme for the simulator (app target, Firebase and every module) |
| **Unit tests** | macOS | Runs the `AllTests` scheme on the newest available iPhone simulator |

Swift packages are cached between runs, and a run is cancelled when a newer commit lands on the same branch.
`main` is protected: pull requests need the **Unit tests** check to pass.

## SwiftLint

```bash
brew install swiftlint
./scripts/lint.sh
```

The configuration enables a set of opt-in rules (`empty_count`, `first_where`, `toggle_bool`, `modifier_order`…) and keeps the default limits slightly relaxed for SwiftUI code (140-character lines, 60-line functions).
Trailing commas are allowed on purpose: they keep diffs of multi-line lists to one line.

## Firebase Crashlytics

Crash reporting uses **Firebase Crashlytics** only (no Analytics). It is linked to the **app target only**: the `Modules/` package doesn't depend on Firebase, so the tests are not affected.

`FirebaseApp.configure()` is called at launch in [`iOSWhoDroppedItApp.swift`](../iOSWhoDroppedIt/iOSWhoDroppedItApp.swift), only when `GoogleService-Info.plist` is in the bundle. A fresh clone runs without it, with Crashlytics disabled.

### Turning Crashlytics on

1. In the Firebase console, add an iOS app with the project's bundle identifier, enable **Crashlytics** and download `GoogleService-Info.plist`.
2. Put the file in `iOSWhoDroppedIt/GoogleService-Info.plist`. The folder is synchronized by Xcode, so the file is bundled automatically. It is listed in `.gitignore` and must not be committed.
3. In Google Cloud Console, restrict the Firebase API key to the app's bundle identifier.

### Checking that a crash is reported

Add a temporary crash trigger (for example a button calling `fatalError("test crash")`), run the app **without the debugger attached**, trigger the crash, launch the app again (the report is sent on the next launch), then check **Firebase console → Crashlytics** after a few minutes. Remove the trigger afterwards.

### Before a TestFlight or App Store release

- **dSYM upload**: add the Crashlytics run-script build phase to the app target, otherwise release crashes are not symbolicated.
- **`PrivacyInfo.xcprivacy`**: required for App Store submission, since Crashlytics collects crash data.

## Not covered yet

- **TestFlight distribution** (Fastlane or Xcode Cloud, App Store Connect API key) requires a paid Apple Developer account. The shared schemes and the CI are ready for it.
- **Preview targets on the command line**: building the `Previews` scheme with `xcodebuild` currently crashes the Swift compiler while expanding the `#Preview` macros of `FeatureRoomPreviews`. This doesn't affect the app or the tests.
