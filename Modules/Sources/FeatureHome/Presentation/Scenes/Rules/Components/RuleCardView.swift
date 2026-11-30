import SwiftUI
import DesignSystem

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
