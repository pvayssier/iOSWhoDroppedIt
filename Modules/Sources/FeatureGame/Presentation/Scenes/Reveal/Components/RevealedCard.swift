import SwiftUI
import DesignSystem

/// Carte du vrai dropper — part identique aux autres cartes joueur, puis se
/// retourne pour révéler la **vraie pochette** du titre qui vient d'être joué.
///
/// `Animatable` sur `angle` : SwiftUI ré-évalue `body` à chaque frame de
/// l'interpolation, ce qui permet de basculer la face pile à 90°. Sans ça, la
/// pochette apparaîtrait en miroir pendant la première moitié du retournement.
struct RevealedCard: View, Animatable {
    /// 0° = face joueur, 180° = face pochette. Animé par la vue parente.
    var angle: Double
    var data: DSPlayerCardData
    var pointsDelta: Int
    var albumCoverURL: URL?

    var animatableData: Double {
        get { angle }
        set { angle = newValue }
    }

    private var showsCover: Bool { angle >= 90 }

    var body: some View {
        ZStack {
            DSPlayerCard(data: data, state: .idle)
                .opacity(showsCover ? 0 : 1)

            coverFace
                // Contre-rotation : la face avant serait sinon rendue en miroir.
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                .opacity(showsCover ? 1 : 0)
        }
        .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0))
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(data.name) a droppé ce titre, plus \(pointsDelta) points")
    }

    // MARK: - Face pochette

    private var coverFace: some View {
        ZStack {
            cover

            // Scrim : garantit la lisibilité du pseudo quelle que soit la pochette.
            LinearGradient(
                colors: [.clear, .black.opacity(0.75)],
                startPoint: .center,
                endPoint: .bottom
            )

            VStack {
                Spacer()
                Text(data.name)
                    .font(DSTypography.displaySmall)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .shadow(color: .black.opacity(0.6), radius: 3, y: 1)
                    .padding(.horizontal, DSSpacing.xxs)
                    .padding(.bottom, DSSpacing.xs)
            }

            Text("+\(pointsDelta) pts")
                .font(DSTypography.displayMicro)
                .tracking(1)
                .foregroundStyle(.white)
                .padding(.horizontal, DSSpacing.xxs)
                .padding(.vertical, 3)
                .background(DSColors.primary, in: RoundedRectangle(cornerRadius: 6))
                .shadow(color: DSColors.primary.opacity(0.4), radius: 6)
                .padding(DSSpacing.xs)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: DSRadius.card))
        .overlay(
            RoundedRectangle(cornerRadius: DSRadius.card)
                .stroke(DSColors.primary, lineWidth: 2)
        )
        .shadow(color: DSColors.primary.opacity(0.3), radius: 40, y: 16)
    }

    /// Pochette distante, avec repli sur le visuel vinyle tant qu'elle charge
    /// (ou si l'URL est absente / l'image indisponible).
    @ViewBuilder
    private var cover: some View {
        if let albumCoverURL {
            AsyncImage(url: albumCoverURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                default:
                    placeholder
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
        } else {
            placeholder
        }
    }

    private var placeholder: some View {
        ZStack {
            DSColors.surface
            DSAlbumArt(size: 72, hue: data.hue)
        }
    }
}
