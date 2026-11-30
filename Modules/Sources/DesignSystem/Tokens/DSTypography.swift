import SwiftUI

public enum DSTypography {

    // MARK: - Display (Space Grotesk)

    public static func display(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    public static let displayHero: Font = display(42, weight: .bold)
    public static let displayLarge: Font = display(38, weight: .bold)
    public static let displayMedium: Font = display(26, weight: .bold)
    public static let displayTitle: Font = display(22, weight: .bold)
    public static let displayHeading: Font = display(18, weight: .bold)
    public static let displayBody: Font = display(15, weight: .semibold)
    public static let displaySmall: Font = display(13, weight: .semibold)
    public static let displayCaption: Font = display(11, weight: .semibold)
    public static let displayMicro: Font = display(9, weight: .bold)

    // MARK: - Body (Inter)

    public static let body: Font = .system(size: 15, weight: .regular)
    public static let bodySmall: Font = .system(size: 13, weight: .regular)
    public static let bodyMicro: Font = .system(size: 12, weight: .regular)

    // MARK: - Mono (JetBrains Mono)

    public static func mono(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }

    public static let monoTimer: Font = mono(64, weight: .bold)
    public static let monoCode: Font = mono(64, weight: .bold)
    public static let monoSmall: Font = mono(13, weight: .semibold)
}
