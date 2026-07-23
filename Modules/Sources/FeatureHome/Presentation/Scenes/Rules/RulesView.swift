import SwiftUI
import DesignSystem

/// Écran "Règles du jeu" — présenté en `.sheet` depuis la Home.
///
/// Parti pris UI : un carrousel paginé (`TabView .page`) pour les 4 étapes,
/// swipe ludique qui invite au jeu, surmonté d'un titre imposant, avec le
/// "conseil de pro" isolé dans un bloc distinct fixe en bas, puis le CTA.
///
/// Les couleurs sont adaptatives Light/Dark via `DSColors` (dynamic provider).
public struct RulesView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selection: Int = 0

    public init() {}

    public var body: some View {
        ZStack {
            DSColors.background.ignoresSafeArea()
            DSNeonAmbience(intensity: 0.8)

            VStack(spacing: DSSpacing.l) {
                header
                carousel
                pageIndicator
                proTip
                DSPrimaryButton("Compris, on joue !", icon: "party.popper.fill") {
                    dismiss()
                }
            }
            .padding(.horizontal, DSSpacing.screenHorizontal)
            .padding(.top, DSSpacing.l)
            .padding(.bottom, DSSpacing.xl)
        }
        .presentationDragIndicator(.visible)
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            HStack(alignment: .top) {
                DSEyebrow("Comment jouer")
                Spacer()
                DSGlassIconButton(systemImage: "xmark") { dismiss() }
            }

            (Text("Les règles\n") + Text("du drop.").foregroundColor(DSColors.primary))
                .font(DSTypography.displayLarge)
                .foregroundStyle(DSColors.text)
                .tracking(-1)
                .lineSpacing(-4)
        }
    }

    // MARK: - Carousel

    private var carousel: some View {
        TabView(selection: $selection) {
            ForEach(Array(Rule.all.enumerated()), id: \.element.id) { index, rule in
                RuleCardView(rule: rule)
                    .padding(.horizontal, DSSpacing.xxs)
                    .tag(index)
            }
        }
        // Indicateur natif masqué : on le remplace par `pageIndicator`, placé
        // dans le VStack pour maîtriser l'espacement sous le carrousel.
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Page indicator (custom)

    private var pageIndicator: some View {
        HStack(spacing: DSSpacing.xs) {
            ForEach(Rule.all.indices, id: \.self) { index in
                Capsule()
                    .fill(index == selection ? DSColors.primary : DSColors.textFaint)
                    .frame(width: index == selection ? 22 : 7, height: 7)
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: selection)
    }

    // MARK: - Pro tip (bloc distinct)

    private var proTip: some View {
        HStack(alignment: .top, spacing: DSSpacing.s) {
            Image(systemName: "lightbulb.max.fill")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(DSColors.accent)
                .shadow(color: DSColors.accent.opacity(0.5), radius: 8, x: 0, y: 3)

            VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                DSEyebrow("Conseil de pro", color: DSColors.accent)
                Text("N'hésite pas à bluffer, chanter ou accuser les autres à voix haute pendant l'écoute pour brouiller les pistes !")
                    .font(DSTypography.bodySmall)
                    .foregroundStyle(DSColors.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(DSSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DSColors.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: DSRadius.glass))
        .overlay(
            RoundedRectangle(cornerRadius: DSRadius.glass)
                .stroke(DSColors.accent.opacity(0.35), lineWidth: 1)
        )
    }
}

// MARK: - Modèle

/// Une étape des règles. `bullets` = les puces détaillant l'action.
struct Rule: Identifiable {
    let id = UUID()
    let step: Int
    let icon: String   // SF Symbol
    let title: String
    let bullets: [String]

    static let all: [Rule] = [
        Rule(
            step: 1,
            icon: "headphones",
            title: "Prépare ton Drop\n(en secret)",
            bullets: [
                "Rejoins la room grâce au code d'invitation partagé par le Host.",
                "Cherche et ajoute tes musiques sans que personne ne le voie. Garde ta poker face."
            ]
        ),
        Rule(
            step: 2,
            icon: "flame.fill",
            title: "Le son tourne",
            bullets: [
                "Le Host lance la partie.",
                "Un extrait de 30 secondes, choisi parmi les sons des joueurs, est diffusé de manière totalement anonyme."
            ]
        ),
        Rule(
            step: 3,
            icon: "target",
            title: "Démasque tes potes",
            bullets: [
                "Qui a bien pu mettre ce morceau ?",
                "Pendant que le chrono tourne, tape sur l'avatar du joueur que tu soupçonnes. Tu peux changer ton vote jusqu'à la dernière seconde !"
            ]
        ),
        Rule(
            step: 4,
            icon: "trophy.fill",
            title: "Révélation & Scores",
            bullets: [
                "Le temps est écoulé : la carte se retourne et révèle le vrai coupable.",
                "Démasque les bons joueurs pour marquer un maximum de points et rafler la soirée."
            ]
        )
    ]
}

// MARK: - Sous-vue carte étape

/// Carte d'une étape des règles — icône stylisée + titre + puces.
/// Extraite volontairement pour rester réutilisable et lisible.
struct RuleCardView: View {
    let rule: Rule

    var body: some View {
        DSGlassCard {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: DSSpacing.l) {
                    header
                    Divider().overlay(DSColors.stroke)
                    bullets
                }
                .padding(DSSpacing.l)
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: DSSpacing.m) {
            ZStack {
                RoundedRectangle(cornerRadius: DSRadius.card)
                    .fill(DSColors.primary.opacity(0.15))
                Image(systemName: rule.icon)
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(DSColors.primary)
                    .shadow(color: DSColors.primary.opacity(0.5), radius: 10, x: 0, y: 4)
            }
            .frame(width: 72, height: 72)

            VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                DSEyebrow("Étape \(rule.step) / \(Rule.all.count)", color: DSColors.accent)
                Text(rule.title)
                    .font(DSTypography.displayTitle)
                    .foregroundStyle(DSColors.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var bullets: some View {
        VStack(alignment: .leading, spacing: DSSpacing.l) {
            ForEach(rule.bullets, id: \.self) { line in
                HStack(alignment: .top, spacing: DSSpacing.s) {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 6, weight: .bold))
                        .foregroundStyle(DSColors.accent)
                        .padding(.top, 8)
                    Text(line)
                        .font(DSTypography.body)
                        .foregroundStyle(DSColors.textMuted)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}
