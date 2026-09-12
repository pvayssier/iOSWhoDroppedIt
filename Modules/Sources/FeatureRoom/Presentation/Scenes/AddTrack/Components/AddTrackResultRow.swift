import SwiftUI
import DesignSystem

/// Ligne de résultat — 4 états visuels : déjà prise (verrouillée), sélectionnée,
/// grisée (une autre est sélectionnée), normale.
struct AddTrackResultRow: View {
    let track: Track
    let isSelected: Bool
    let hasSelection: Bool
    /// Déjà choisie par un joueur de la room (moi compris) → non sélectionnable.
    let isTaken: Bool
    let onTap: () -> Void

    private var isDimmed: Bool { isTaken || (hasSelection && !isSelected) }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: DSSpacing.s) {
                ZStack(alignment: .topTrailing) {
                    coverImage
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 22, height: 22)
                            .background(DSColors.primary, in: Circle())
                            .overlay(Circle().stroke(DSColors.background, lineWidth: 2))
                            .offset(x: 4, y: -4)
                    }
                }

                VStack(alignment: .leading, spacing: 1) {
                    Text(track.title).font(DSTypography.displayBody).foregroundStyle(DSColors.text).lineLimit(1)
                    Text("\(track.artist) · \(formatDuration(track.durationSec))")
                        .font(DSTypography.bodySmall)
                        .foregroundStyle(DSColors.textMuted)
                        .lineLimit(1)
                }
                Spacer(minLength: DSSpacing.xs)

                trailingBadge
            }
            .padding(.vertical, DSSpacing.s)
            .padding(.horizontal, DSSpacing.xs)
            .opacity(isDimmed ? 0.32 : 1)
        }
        .buttonStyle(.plain)
        .disabled(isTaken)
        .accessibilityLabel("\(track.title), \(track.artist)")
        .accessibilityHint(
            isTaken
                ? "Déjà choisie par un joueur, indisponible"
                : (isSelected ? "Sélectionnée, appuyez pour désélectionner" : "Appuyez pour sélectionner")
        )
    }

    @ViewBuilder
    private var coverImage: some View {
        if let url = track.albumCoverURL {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    DSAlbumArt(size: 48, hue: 280)
                case .success(let image):
                    image.resizable().aspectRatio(contentMode: .fill)
                case .failure:
                    DSAlbumArt(size: 48, hue: 280)
                @unknown default:
                    DSAlbumArt(size: 48, hue: 280)
                }
            }
            .frame(width: 48, height: 48)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        } else {
            DSAlbumArt(size: 48, hue: 280)
        }
    }

    @ViewBuilder
    private var trailingBadge: some View {
        if isTaken {
            Text("DÉJÀ PRIS")
                .font(DSTypography.displayMicro)
                .tracking(1)
                .foregroundStyle(DSColors.textFaint)
                .padding(.horizontal, DSSpacing.xs + 2)
                .padding(.vertical, 6)
                .background(DSColors.stroke.opacity(0.35), in: RoundedRectangle(cornerRadius: 10))
        } else if isSelected {
            Text("SÉLECTIONNÉ")
                .font(DSTypography.displayMicro)
                .tracking(1)
                .foregroundStyle(DSColors.primary)
                .padding(.horizontal, DSSpacing.xs + 2)
                .padding(.vertical, 6)
                .background(DSColors.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
        } else if isDimmed {
            Image(systemName: "xmark")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(DSColors.textFaint)
                .frame(width: 32, height: 32)
                .overlay(Circle().stroke(DSColors.stroke, lineWidth: 1))
        } else {
            Image(systemName: "plus")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(DSColors.primary)
                .frame(width: 32, height: 32)
                .background(DSColors.primary.opacity(0.08), in: Circle())
        }
    }

    private func formatDuration(_ sec: Int) -> String {
        String(format: "%d:%02d", sec / 60, sec % 60)
    }
}
