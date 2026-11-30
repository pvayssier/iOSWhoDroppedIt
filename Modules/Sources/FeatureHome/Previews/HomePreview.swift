import SwiftUI
import FeatureHome

#Preview("Home — Default") {
    let viewModel = HomeViewModel()
    return HomeView(viewModel: viewModel, coordinator: HomeCoordinator())
}
