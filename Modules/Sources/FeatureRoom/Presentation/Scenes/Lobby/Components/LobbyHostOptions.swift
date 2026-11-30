import SwiftUI
import DesignSystem

/// Réglages host du Lobby.
///
/// Seul "Musiques par joueur" est réellement configurable, donc c'est le seul
/// réglage affiché : montrer des lignes figées ("Catégorie imposée", "Chrono de
/// vote") laissait croire à des options désactivées plutôt qu'absentes.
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
            OptionRow(label: "Musiques par joueur", value: "\(maxTracksPerPlayer)")
        }
    }
}

/// Ligne read-only — utilisée pour les joueurs non-host, qui voient le réglage
/// choisi par le host sans pouvoir y toucher.
private struct OptionRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label).font(DSTypography.body).foregroundStyle(DSColors.text)
            Spacer()
            Text(value)
                .font(DSTypography.displayBody)
                .foregroundStyle(DSColors.textMuted)
                .padding(.horizontal, DSSpacing.xs)
                .padding(.vertical, 6)
                .background(
                    DSColors.text.opacity(0.03),
                    in: RoundedRectangle(cornerRadius: 10)
                )
        }
        .padding(.horizontal, DSSpacing.m)
        .padding(.vertical, 14)
    }
}
