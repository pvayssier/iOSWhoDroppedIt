import SwiftUI
import DesignSystem

/// Scène secondaire — saisie du code + pseudo pour rejoindre.
/// Réutilise le HomeViewModel pour le binding pseudo (cohérent : on ne re-saisit
/// pas son pseudo entre Home et JoinRoom).
public struct JoinRoomView: View {
    @Bindable var viewModel: HomeViewModel
    let coordinator: HomeCoordinator

    public init(viewModel: HomeViewModel, coordinator: HomeCoordinator) {
        self.viewModel = viewModel
        self.coordinator = coordinator
    }

    public var body: some View {
        ZStack {
            DSColors.background.ignoresSafeArea()
            DSNeonAmbience(intensity: 0.7)

            VStack(alignment: .leading, spacing: DSSpacing.l) {
                DSEyebrow("Rejoindre une room")
                Text("Entre le code à 6 chiffres")
                    .font(DSTypography.displayLarge)
                    .foregroundStyle(DSColors.text)

                DSField("Pseudo", text: $viewModel.nickname, placeholder: "djnight_42")
                DSField("Code", text: $viewModel.roomCode, placeholder: "493712", textCase: .uppercase)

                Spacer()

                DSPrimaryButton("Rejoindre") {
                    guard viewModel.canJoin else { return }
                    coordinator.onJoinRoom?(viewModel.roomCode.uppercased(), viewModel.sanitizedNickname)
                }
                .opacity(viewModel.canJoin ? 1 : 0.5)
            }
            .padding(DSSpacing.screenHorizontal)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
