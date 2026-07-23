import SwiftUI
import DesignSystem

/// Bottom sheet du Reveal — podium Top 3 + le reste en liste.
/// Le bouton "Suivant" est affiché uniquement pour le host.
/// Quand le pool est épuisé, le serveur émet gameEnded → AppCoordinator route
/// vers RecapView. Ce sheet ne gère plus cet état de fin.
struct RevealScoreboardSheet: View {
    let entries: [ScoreboardEntry]
    let isHost: Bool
    let isAdvancing: Bool
    let onNext: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(
                colors: [.clear, DSColors.background],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 40)

            VStack(alignment: .leading, spacing: DSSpacing.s) {
                header
                if entries.count >= 3 {
                    podiumRow
                }
                restRows
                if !isHost {
                    Text("En attente du host…")
                        .font(DSTypography.bodySmall)
                        .foregroundStyle(DSColors.textMuted)
                        .frame(maxWidth: .infinity)
                        .padding(.top, DSSpacing.xs)
                }
            }
            .padding(.horizontal, DSSpacing.m)
            .padding(.top, DSSpacing.m)
            .padding(.bottom, DSSpacing.xl + 16)
            .background(DSColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: DSRadius.sheet))
            .overlay(
                RoundedRectangle(cornerRadius: DSRadius.sheet)
                    .stroke(DSColors.stroke, lineWidth: 1)
            )
            .shadow(color: DSColors.primary.opacity(0.1), radius: 40, y: -8)
            .padding(.horizontal, DSSpacing.s)
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                DSEyebrow("Classement")
                Text("Top 3")
                    .font(DSTypography.displayHeading)
                    .foregroundStyle(DSColors.text)
            }
            Spacer()
            if isHost {
                Button(action: onNext) {
                    HStack(spacing: 4) {
                        if isAdvancing { ProgressView().tint(.white).scaleEffect(0.7) }
                        Text("Suivant").font(DSTypography.displayCaption)
                        Image(systemName: "chevron.right").font(.system(size: 10, weight: .bold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, DSSpacing.s)
                    .padding(.vertical, DSSpacing.xs)
                    .background(DSColors.primary, in: Capsule())
                    .shadow(color: DSColors.primary.opacity(0.4), radius: 12, y: 4)
                }
                .disabled(isAdvancing)
            }
        }
    }

    private var podiumRow: some View {
        HStack(spacing: DSSpacing.xs) {
            ForEach(entries.prefix(3)) { entry in
                RevealPodiumCard(entry: entry)
            }
        }
    }

    private var restRows: some View {
        VStack(spacing: 0) {
            ForEach(entries.dropFirst(3)) { entry in
                RevealScoreRow(entry: entry)
                if entry.rank != entries.last?.rank {
                    Divider().overlay(DSColors.stroke)
                }
            }
        }
    }
}
