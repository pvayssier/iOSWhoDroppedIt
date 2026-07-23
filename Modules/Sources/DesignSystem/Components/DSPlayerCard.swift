import SwiftUI

/// Données rendues par DSPlayerCard — découplées des Entities du Domain.
/// Les features mappent leur `Player` vers cette struct avant de l'afficher.
public struct DSPlayerCardData: Equatable, Sendable {
    public let initials: String
    public let name: String
    public let hue: Double
    public let isReady: Bool
    public let isYou: Bool

    public init(initials: String, name: String, hue: Double, isReady: Bool = false, isYou: Bool = false) {
        self.initials = initials
        self.name = name
        self.hue = hue
        self.isReady = isReady
        self.isYou = isYou
    }
}

public enum DSPlayerCardState: Equatable, Sendable {
    case idle
    case selected
    case host
}

public enum DSPlayerCardBadge: Equatable, Sendable {
    case correct
    case wrong
}

/// Carte joueur carrée, utilisée dans le Lobby, le Game (vote) et le Reveal.
public struct DSPlayerCard: View {
    private let data: DSPlayerCardData
    private let state: DSPlayerCardState
    private let badge: DSPlayerCardBadge?
    private let revealed: Bool

    public init(
        data: DSPlayerCardData,
        state: DSPlayerCardState = .idle,
        badge: DSPlayerCardBadge? = nil,
        revealed: Bool = false
    ) {
        self.data = data
        self.state = state
        self.badge = badge
        self.revealed = revealed
    }

    public var body: some View {
        ZStack {
            background

            VStack(spacing: DSSpacing.xs) {
                if revealed {
                    DSAlbumArt(size: 64, hue: data.hue)
                } else {
                    DSAvatar(initials: data.initials, hue: data.hue, size: 64)
                }
                Text(data.name)
                    .font(DSTypography.displaySmall)
                    .foregroundStyle(DSColors.text)
                    .lineLimit(1)
            }
            .padding(DSSpacing.s)

            if state == .host {
                hostBadge
            }
            if data.isReady {
                readyDot
            }
            if let badge {
                feedbackBadge(badge)
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }

    // MARK: - Subviews

    private var background: some View {
        RoundedRectangle(cornerRadius: DSRadius.card)
            .fill(DSColors.surface)
            .overlay(
                RoundedRectangle(cornerRadius: DSRadius.card)
                    .stroke(borderColor, lineWidth: state == .selected ? 2 : 1)
            )
            .shadow(color: shadowColor, radius: state == .selected ? 30 : 16, x: 0, y: 6)
    }

    private var borderColor: Color {
        switch state {
        case .selected: return DSColors.primary
        case .host: return DSColors.accent
        case .idle: return DSColors.stroke
        }
    }

    private var shadowColor: Color {
        state == .selected ? DSColors.primary.opacity(0.25) : .black.opacity(0.06)
    }

    private var hostBadge: some View {
        Text("HOST")
            .font(DSTypography.displayMicro)
            .tracking(1)
            .foregroundStyle(DSColors.accent)
            .padding(.horizontal, DSSpacing.xxs)
            .padding(.vertical, 3)
            .background(DSColors.accent.opacity(0.25), in: RoundedRectangle(cornerRadius: 6))
            .padding(DSSpacing.xs)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var readyDot: some View {
        Circle()
            .fill(DSColors.secondary)
            .frame(width: 10, height: 10)
            .shadow(color: DSColors.secondary, radius: 5)
            .padding(DSSpacing.xs)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
    }

    private func feedbackBadge(_ badge: DSPlayerCardBadge) -> some View {
        Image(systemName: badge == .correct ? "checkmark" : "xmark")
            .font(.system(size: 14, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: 28, height: 28)
            .background(badge == .correct ? DSColors.success : DSColors.danger, in: Circle())
            .overlay(Circle().stroke(DSColors.background, lineWidth: 2))
            .shadow(color: (badge == .correct ? DSColors.success : DSColors.danger).opacity(0.5), radius: 8)
            .offset(x: 14, y: 14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
    }
}

/// Variante "Toi" — carte désactivée, dashed border, pour la grille de vote.
public struct DSYouCard: View {
    private let data: DSPlayerCardData

    public init(data: DSPlayerCardData) {
        self.data = data
    }

    public var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: DSRadius.card)
                .fill(DSColors.text.opacity(0.025))
                .overlay(
                    RoundedRectangle(cornerRadius: DSRadius.card)
                        .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                        .foregroundStyle(DSColors.stroke)
                )

            VStack(spacing: DSSpacing.xs) {
                DSAvatar(initials: data.initials, hue: data.hue, size: 64)
                    .opacity(0.5)
                Text("\(data.name) · ne peux pas")
                    .font(DSTypography.displaySmall)
                    .foregroundStyle(DSColors.textMuted)
                    .lineLimit(1)
            }
            .padding(DSSpacing.s)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}
