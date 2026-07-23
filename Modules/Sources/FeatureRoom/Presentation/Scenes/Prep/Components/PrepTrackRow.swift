import SwiftUI
import DesignSystem

/// Slot rempli dans "Mes musiques" — AlbumArt + title/artist + bouton X pour retirer.
struct PrepTrackRow: View {
    let track: Track
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: DSSpacing.s) {
            coverImage
            VStack(alignment: .leading, spacing: 1) {
                Text(track.title)
                    .font(DSTypography.displayBody)
                    .foregroundStyle(DSColors.text)
                    .lineLimit(1)
                Text(track.artist)
                    .font(DSTypography.bodySmall)
                    .foregroundStyle(DSColors.textMuted)
                    .lineLimit(1)
            }
            Spacer(minLength: DSSpacing.xs)
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(DSColors.textFaint)
                    .frame(width: 32, height: 32)
                    .overlay(Circle().stroke(DSColors.stroke, lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
        .padding(DSSpacing.xs + 2)
        .background(DSColors.surface, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(DSColors.stroke, lineWidth: 1))
    }

    @ViewBuilder
    private var coverImage: some View {
        if let url = track.albumCoverURL {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let img): img.resizable().aspectRatio(contentMode: .fill)
                default: DSAlbumArt(size: 48, hue: 280)
                }
            }
            .frame(width: 48, height: 48)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        } else {
            DSAlbumArt(size: 48, hue: 280)
        }
    }
}
