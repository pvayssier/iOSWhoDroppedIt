import SwiftUI
import FeatureHome

// Home n'a aucune dépendance réseau → preview triviale, juste passer
// un HomeViewModel + HomeCoordinator vide.
// Édite le pseudo dans le `viewModel.nickname` pour voir le rendu changer.

#Preview("Home — Default") {
    let viewModel = HomeViewModel()
    return HomeView(viewModel: viewModel, coordinator: HomeCoordinator())
}
//
//#Preview("Home — Pseudo long") {
//    let viewModel = HomeViewModel()
//    viewModel.nickname = "djnight_42_le_dropper_supreme"
//    return HomeView(viewModel: viewModel, coordinator: HomeCoordinator())
//}
//
//#Preview("Home — Empty (CTA disabled)") {
//    let viewModel = HomeViewModel()
//    viewModel.nickname = ""  // canCreate → false, CTA Créer grisé
//    return HomeView(viewModel: viewModel, coordinator: HomeCoordinator())
//}
//
//#Preview("JoinRoom") {
//    let viewModel = HomeViewModel()
//    viewModel.nickname = "Marco"
//    return NavigationStack {
//        JoinRoomView(viewModel: viewModel, coordinator: HomeCoordinator())
//    }
//}
