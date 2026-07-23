import SwiftUI
import UIKit
import DesignSystem

/// Affiche le code de la room en monospace 64pt, avec halo Primary sur les 3
/// premiers chiffres, et un chip "copier" sous le code.
struct LobbyCodeSection: View {
    let state: LobbyState
    let roomCode: String

    @State private var copiedFeedback: Bool = false

    var body: some View {
        VStack(spacing: DSSpacing.s) {
            DSEyebrow("Code d'invitation")

            switch state {
            case .connecting:
                connectingPlaceholder
            case .ready:
                codeDisplay
                copyChip
            case .failed(let message):
                Text(message)
                    .font(DSTypography.body)
                    .foregroundStyle(DSColors.danger)
                    .multilineTextAlignment(.center)
                    .padding(.top, DSSpacing.s)
            }
        }
    }

    private var connectingPlaceholder: some View {
        HStack(spacing: DSSpacing.s) {
            ProgressView().tint(DSColors.primary)
            Text("En attente du serveur…")
                .font(DSTypography.displayBody)
                .foregroundStyle(DSColors.textMuted)
        }
        .frame(height: 96)
    }

    private var codeDisplay: some View {
        HStack(spacing: 4) {
            ForEach(Array(roomCode.enumerated()), id: \.offset) { idx, char in
                Text(String(char))
                    .font(DSTypography.monoCode)
                    .foregroundStyle(idx < 3 ? DSColors.primary : DSColors.text)
                    .shadow(color: idx < 3 ? DSColors.primary.opacity(0.5) : .clear, radius: 24)
                    .frame(minWidth: 38)
            }
        }
    }

    private var copyChip: some View {
        Button {
            UIPasteboard.general.string = roomCode
            showCopiedFeedback()
        } label: {
            HStack(spacing: DSSpacing.xs) {
                Image(systemName: copiedFeedback ? "checkmark" : "doc.on.doc")
                    .font(.system(size: 12, weight: .semibold))
                Text(copiedFeedback ? "Copié !" : "Toucher pour copier")
                    .font(DSTypography.bodySmall)
            }
            .foregroundStyle(DSColors.textMuted)
            .padding(.horizontal, DSSpacing.s)
            .padding(.vertical, DSSpacing.xs)
            .background(DSColors.surface, in: Capsule())
            .overlay(Capsule().stroke(DSColors.stroke, lineWidth: 1))
        }
    }

    private func showCopiedFeedback() {
        withAnimation { copiedFeedback = true }
        Task {
            try? await Task.sleep(for: .seconds(1.5))
            withAnimation { copiedFeedback = false }
        }
    }
}
