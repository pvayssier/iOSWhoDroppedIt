import SwiftUI

/// Surface publique de la feature Home.
public struct HomeFeatureView: View {
    @State private var coordinator: HomeCoordinator
    @State private var viewModel = HomeViewModel()

    public init(
        onCreateRoom: @escaping (_ nickname: String) -> Void,
        onJoinRoom: @escaping (_ code: String, _ nickname: String) -> Void
    ) {
        let coord = HomeCoordinator()
        coord.onCreateRoom = onCreateRoom
        coord.onJoinRoom = onJoinRoom
        self._coordinator = State(initialValue: coord)
    }

    public var body: some View {
        NavigationStack(path: $coordinator.path) {
            HomeView(viewModel: viewModel, coordinator: coordinator)
        }
    }
}
