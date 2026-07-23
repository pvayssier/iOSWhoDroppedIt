import SwiftUI
import DesignSystem

/// Réglages host du Lobby — liste de paramètres de la partie.
/// Actuellement seule "Musiques par joueur" est réellement configurable
/// (les autres restent en dur pour V1).
struct LobbyHostOptions: View {
    let isHost: Bool
    let maxTracksPerPlayer: Int
    let onMaxTracksChange: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            DSEyebrow(isHost ? "Réglages · Host" : "Réglages de la partie")
                .padding(.horizontal, DSSpacing.xxs)

            VStack(spacing: 0) {
                maxTracksRow
                Divider().overlay(DSColors.stroke)
                OptionRow(label: "Catégorie imposée", value: "Aucune", isEditable: false)
                Divider().overlay(DSColors.stroke)
                OptionRow(label: "Chrono de vote", value: "30 s", isEditable: false, isLast: true)
            }
            .background(DSColors.surface, in: RoundedRectangle(cornerRadius: DSRadius.card))
            .overlay(RoundedRectangle(cornerRadius: DSRadius.card).stroke(DSColors.stroke, lineWidth: 1))
        }
    }

    /// Ligne "Musiques par joueur" — pickable pour le host, read-only pour les autres.
    @ViewBuilder
    private var maxTracksRow: some View {
        if isHost {
            HStack {
                Text("Musiques par joueur")
                    .font(DSTypography.body)
                    .foregroundStyle(DSColors.text)
                Spacer()
                Menu {
                    ForEach(1...5, id: \.self) { n in
                        Button {
                            onMaxTracksChange(n)
                        } label: {
                            HStack {
                                Text("\(n)")
                                if n == maxTracksPerPlayer {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text("\(maxTracksPerPlayer)").font(DSTypography.displayBody)
                        Image(systemName: "chevron.down").font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(DSColors.primary)
                    .padding(.horizontal, DSSpacing.xs)
                    .padding(.vertical, 6)
                    .background(DSColors.primary.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                }
            }
            .padding(.horizontal, DSSpacing.m)
            .padding(.vertical, 14)
        } else {
            OptionRow(label: "Musiques par joueur", value: "\(maxTracksPerPlayer)", isEditable: false)
        }
    }
}

/// Ligne read-only pour les options non éditables encore.
private struct OptionRow: View {
    let label: String
    let value: String
    let isEditable: Bool
    var isLast: Bool = false

    var body: some View {
        HStack {
            Text(label).font(DSTypography.body).foregroundStyle(DSColors.text)
            Spacer()
            Text(value)
                .font(DSTypography.displayBody)
                .foregroundStyle(isEditable ? DSColors.primary : DSColors.textMuted)
                .padding(.horizontal, DSSpacing.xs)
                .padding(.vertical, 6)
                .background(
                    (isEditable ? DSColors.primary.opacity(0.1) : DSColors.text.opacity(0.03)),
                    in: RoundedRectangle(cornerRadius: 10)
                )
        }
        .padding(.horizontal, DSSpacing.m)
        .padding(.vertical, 14)
    }
}
