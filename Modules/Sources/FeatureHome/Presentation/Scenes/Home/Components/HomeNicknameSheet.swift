import SwiftUI
import DesignSystem

/// Sheet d'édition du pseudo, présentée depuis HomeView.
/// Tant qu'on n'a pas d'auth, c'est le seul moyen de changer son pseudo.
struct HomeNicknameSheet: View {
    @Bindable var viewModel: HomeViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.l) {
            DSEyebrow("Ton pseudo")
            Text("Comment veux-tu apparaître ?")
                .font(DSTypography.displayHeading)
                .foregroundStyle(DSColors.text)

            DSField("Pseudo", text: $viewModel.nickname, placeholder: "djnight_42")

            Spacer()

            DSPrimaryButton("Valider") { dismiss() }
        }
        .padding(DSSpacing.l)
        .background(DSColors.background)
    }
}
