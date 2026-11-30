import Foundation
import Factory
@testable import FeatureRoom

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
