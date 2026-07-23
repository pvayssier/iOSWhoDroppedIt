import Foundation
import Factory
@testable import FeatureRoom

/// Enregistre des mocks dans le container Factory pour un test.
/// Les VMs résolvent `roomRepository` / `musicSearchRepository` à leur init :
/// il faut donc enregistrer AVANT de construire la VM.
@MainActor
enum TestContainer {
    @discardableResult
    static func registerRoom(_ mock: MockRoomRepository) -> MockRoomRepository {
        Container.shared.roomRepository.register { mock }
        return mock
    }

    @discardableResult
    static func registerMusic(_ mock: MockMusicSearchRepository) -> MockMusicSearchRepository {
        Container.shared.musicSearchRepository.register { mock }
        return mock
    }
}

/// Attend qu'une condition devienne vraie (pour la logique asynchrone : Task
/// dans onAppear, debounce de recherche). Poll léger avec timeout.
@MainActor
func waitUntil(
    timeout: Duration = .seconds(2),
    _ condition: () -> Bool
) async {
    let start = ContinuousClock.now
    while !condition() {
        if ContinuousClock.now - start > timeout { return }
        try? await Task.sleep(for: .milliseconds(10))
    }
}
