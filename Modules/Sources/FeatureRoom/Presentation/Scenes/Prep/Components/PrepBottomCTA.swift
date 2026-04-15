import SwiftUI
import DesignSystem

/// CTA du bas de Prep — dispatche selon (isHost, canReady, isLocalReady, allNonHostReady).
///
/// - Host, pas tous prêts  → waiting label "En attente 4/6"
/// - Host, tous prêts      → PrimaryButton "Lancer la partie"
/// - Guest, pas prêt       → PrimaryButton "Prêt (X/Y)" (grisé si canReady=false)
/// - Guest, prêt           → outlined confirmé "Prêt · X/Y" (toggleable)
struct PrepBottomCTA: View {
    let isHost: Bool
    let isLocalReady: Bool
    let canReady: Bool
    let allNonHostReady: Bool
    let readyCount: Int
    let totalCount: Int
    let isBusy: Bool

    let onReadyTap: () -> Void
    let onStartTap: () -> Void

    var body: some View {
        if isHost {
            hostVariant
        } else {
            guestVariant
        }
    }

    // MARK: - Host

    @ViewBuilder
    private var hostVariant: some View {
        if allNonHostReady {
            DSPrimaryButton("Lancer la partie", isLoading: isBusy, action: onStartTap)
        } else {
            waitingLabel
        }
    }

    private var waitingLabel: some View {
        Text("En attente des joueurs · \(readyCount)/\(totalCount)")
            .font(DSTypography.displayBody)
            .foregroundStyle(DSColors.textMuted)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(DSColors.surface, in: RoundedRectangle(cornerRadius: DSRadius.button))
            .overlay(
                RoundedRectangle(cornerRadius: DSRadius.button)
                    .stroke(DSColors.stroke, lineWidth: 1.5)
            )
    }

    // MARK: - Guest

    @ViewBuilder
    private var guestVariant: some View {
        if isLocalReady {
            readyConfirmedButton
        } else {
            readyPrimaryButton
        }
    }

    /// État "prêt validé" — outlined check, tappable pour dé-marquer.
    private var readyConfirmedButton: some View {
        Button(action: onReadyTap) {
            HStack(spacing: DSSpacing.xs) {
                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .bold))
                Text("Prêt · \(readyCount)/\(totalCount)")
                    .font(DSTypography.displayBody)
            }
            .foregroundStyle(DSColors.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(DSColors.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: DSRadius.button))
            .overlay(
                RoundedRectangle(cornerRadius: DSRadius.button)
                    .stroke(DSColors.primary, lineWidth: 1.5)
            )
        }
        .disabled(isBusy)
    }

    /// État "pas prêt" — Primary CTA. Grisé si canReady=false (slots incomplets).
    private var readyPrimaryButton: some View {
        DSPrimaryButton(
            "Prêt (\(readyCount)/\(totalCount))",
            isLoading: isBusy,
            action: onReadyTap
        )
        .disabled(!canReady)
        .opacity(canReady ? 1 : 0.5)
    }
}
