import SwiftUI
import DesignSystem

/// Affiché à la place de la grille pour le joueur qui a drop la track courante.
/// Pas de vote possible — on attend les autres.
struct GameDropperPanel: View {
    let voteCount: Int
    let expectedVotes: Int

    var body: some View {
        VStack(spacing: DSSpacing.m) {
            Image(systemName: "music.note.list")
                .font(.system(size: 36, weight: .bold))
                .foregroundStyle(DSColors.primary)
                .padding(DSSpacing.l)
                .background(DSColors.primary.opacity(0.1), in: Circle())

            VStack(spacing: DSSpacing.xxs) {
                Text("Tu as drop ce son")
                    .font(DSTypography.displayHeading)
                    .foregroundStyle(DSColors.text)
                Text("Attends que les autres devinent qui l'a ajouté.")
                    .font(DSTypography.bodySmall)
                    .foregroundStyle(DSColors.textMuted)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 6) {
                Image(systemName: "person.2.fill")
                    .font(.system(size: 11, weight: .semibold))
                Text("\(voteCount) / \(expectedVotes) ont voté")
                    .font(DSTypography.displayCaption)
            }
            .foregroundStyle(DSColors.textMuted)
            .padding(.horizontal, DSSpacing.s)
            .padding(.vertical, DSSpacing.xs)
            .background(DSColors.surface, in: Capsule())
            .overlay(Capsule().stroke(DSColors.stroke, lineWidth: 1))
        }
        .padding(.vertical, DSSpacing.l)
        .frame(maxWidth: .infinity)
        .background(DSColors.surface, in: RoundedRectangle(cornerRadius: DSRadius.card))
        .overlay(RoundedRectangle(cornerRadius: DSRadius.card).stroke(DSColors.stroke, lineWidth: 1))
    }
}
