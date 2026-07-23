import SwiftUI
import Core
import DesignSystem

/// Bandeau "now playing" en bas de l'écran Game — glass card avec bouton play/pause host.
struct GameNowPlayingBanner: View {
    let track: PlayingTrackInfo
    let elapsedSec: Int
    let isPlaying: Bool
    let isHost: Bool
    let onTogglePlay: () -> Void

    var body: some View {
        DSGlassCard {
            HStack(spacing: DSSpacing.s + 2) {
                albumImage
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(isPlaying ? DSColors.primary : DSColors.textMuted)
                            .frame(width: 6, height: 6)
                            .shadow(color: isPlaying ? DSColors.primary : .clear, radius: 4)
                        DSEyebrow("En cours · 0:\(String(format: "%02d", min(elapsedSec, 30))) / 0:30")
                    }
                    Text(track.title)
                        .font(DSTypography.displayHeading)
                        .foregroundStyle(DSColors.text)
                        .lineLimit(1)
                    Text(track.artist)
                        .font(DSTypography.bodySmall)
                        .foregroundStyle(DSColors.textMuted)
                }
                Spacer()
                if isHost {
                    Button(action: onTogglePlay) {
                        Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 50, height: 50)
                            .background(DSColors.primary, in: Circle())
                            .shadow(color: DSColors.primary.opacity(0.45), radius: 18, y: 6)
                    }
                }
            }
            .padding(DSSpacing.s + 2)
        }
    }

    @ViewBuilder
    private var albumImage: some View {
        if let url = track.albumCoverURL {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let img): img.resizable().aspectRatio(contentMode: .fill)
                default: DSAlbumArt(size: 56, hue: 210)
                }
            }
            .frame(width: 56, height: 56)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        } else {
            DSAlbumArt(size: 56, hue: 210)
        }
    }
}
