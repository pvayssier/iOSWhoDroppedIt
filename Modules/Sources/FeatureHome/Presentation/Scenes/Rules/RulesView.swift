import SwiftUI
import DesignSystem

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
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Page indicator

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

    // MARK: - Pro tip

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
