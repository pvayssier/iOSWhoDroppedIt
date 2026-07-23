import SwiftUI

/// Champ de saisie avec label flottant + animation focus accent.
/// Style aligné sur le mock Auth/Lobby.
public struct DSField: View {
    @Binding private var text: String
    @FocusState private var isFocused: Bool
    private let label: String
    private let placeholder: String
    private let isSecure: Bool
    private let textCase: Text.Case?

    public init(
        _ label: String,
        text: Binding<String>,
        placeholder: String = "",
        isSecure: Bool = false,
        textCase: Text.Case? = nil
    ) {
        self.label = label
        self._text = text
        self.placeholder = placeholder
        self.isSecure = isSecure
        self.textCase = textCase
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label.uppercased())
                .font(DSTypography.displayCaption)
                .tracking(0.4)
                .foregroundStyle(isFocused ? DSColors.accent : DSColors.textMuted)

            field
                .font(DSTypography.body)
                .foregroundStyle(DSColors.text)
                .focused($isFocused)
                .textCase(textCase)
        }
        .padding(.horizontal, DSSpacing.m)
        .padding(.vertical, DSSpacing.s)
        .frame(height: 56)
        .background(DSColors.surfaceSunken, in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isFocused ? DSColors.accent : .clear, lineWidth: 1.5)
        )
        .background(
            // Halo focus
            RoundedRectangle(cornerRadius: 14)
                .stroke(isFocused ? DSColors.accent.opacity(0.18) : .clear, lineWidth: 4)
        )
        .animation(.easeInOut(duration: 0.2), value: isFocused)
    }

    @ViewBuilder
    private var field: some View {
        if isSecure {
            SecureField(placeholder, text: $text)
        } else {
            TextField(placeholder, text: $text)
        }
    }
}
