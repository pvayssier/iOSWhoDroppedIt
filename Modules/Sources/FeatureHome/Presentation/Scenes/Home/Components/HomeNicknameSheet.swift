import SwiftUI
import DesignSystem
import DI

/// Sheet d'édition du pseudo, présentée depuis HomeView.
/// Tant qu'on n'a pas d'auth, c'est le seul moyen de changer son pseudo.
struct HomeNicknameSheet: View {
    @Bindable var viewModel: HomeViewModel
    @Environment(\.dismiss) private var dismiss

    /// Override du thème (Système/Clair/Sombre) — partagé avec RootView via AppStorage.
    @AppStorage(AppTheme.storageKey) private var theme: AppTheme = .system

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.l) {
            DSEyebrow("Ton pseudo")
            Text("Comment veux-tu apparaître ?")
                .font(DSTypography.displayHeading)
                .foregroundStyle(DSColors.text)

            DSField("Pseudo", text: $viewModel.nickname, placeholder: "djnight_42")

            themePicker

            #if DEBUG
            debugBackendToggle
            #endif

            Spacer()

            DSPrimaryButton("Valider") { dismiss() }
        }
        .padding(DSSpacing.l)
        .background(DSColors.background)
    }

    /// Sélecteur de thème — override immédiat du réglage système.
    private var themePicker: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            DSEyebrow("Thème")
            Picker("Thème", selection: $theme) {
                ForEach(AppTheme.allCases) { option in
                    Label(option.label, systemImage: option.icon).tag(option)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    #if DEBUG
    /// Bascule dev (localhost) / prod (cloud) — visible en DEBUG uniquement.
    /// Prend effet au prochain lancement (l'env est figé au bootstrap).
    @State private var useProduction: Bool = DebugBackend.useProduction

    private var debugBackendToggle: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            DSEyebrow("Debug · Backend")
            Toggle(isOn: $useProduction) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(useProduction ? "Prod (cloud)" : "Dev (localhost)")
                        .font(DSTypography.displayBody)
                        .foregroundStyle(DSColors.text)
                    Text("Effet au prochain lancement")
                        .font(DSTypography.bodyMicro)
                        .foregroundStyle(DSColors.textMuted)
                }
            }
            .tint(DSColors.primary)
            .onChange(of: useProduction) { _, newValue in
                DebugBackend.useProduction = newValue
            }
        }
        .padding(DSSpacing.m)
        .background(DSColors.surface, in: RoundedRectangle(cornerRadius: DSRadius.card))
        .overlay(
            RoundedRectangle(cornerRadius: DSRadius.card)
                .stroke(DSColors.stroke, lineWidth: 1)
        )
    }
    #endif
}
