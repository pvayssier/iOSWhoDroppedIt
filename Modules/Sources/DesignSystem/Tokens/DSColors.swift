import SwiftUI
import UIKit

public enum DSColors {

    // MARK: - Adaptive (Light/Dark)

    public static let primary = adaptive(
        light: hex(0x5E2BFF),
        dark: hex(0xD1B3FF)
    )

    public static let secondary = adaptive(
        light: hex(0x00F0B5),
        dark: hex(0x5E2BFF)
    )

    public static let accent = adaptive(
        light: hex(0xD1B3FF),
        dark: hex(0x00F0B5)
    )

    public static let background = adaptive(
        light: hex(0xF4F2F7),
        dark: hex(0x0D0914)
    )

    public static let surface = adaptive(
        light: .white,
        dark: hex(0x171121)
    )

    public static let surfaceSunken = adaptive(
        light: hex(0xE9E6EF),
        dark: hex(0x08050E)
    )

    public static let text = adaptive(
        light: hex(0x0D0914),
        dark: hex(0xF4F2F7)
    )

    public static let textMuted = adaptive(
        light: hex(0x0D0914).withAlphaComponent(0.55),
        dark: hex(0xF4F2F7).withAlphaComponent(0.6)
    )

    public static let textFaint = adaptive(
        light: hex(0x0D0914).withAlphaComponent(0.35),
        dark: hex(0xF4F2F7).withAlphaComponent(0.32)
    )

    public static let stroke = adaptive(
        light: hex(0x0D0914).withAlphaComponent(0.08),
        dark: hex(0xF4F2F7).withAlphaComponent(0.08)
    )

    public static let danger = adaptive(
        light: hex(0xFF3D6E),
        dark: hex(0xFF5577)
    )

    public static let success = Color(hex(0x22D27E))

    // MARK: - Helpers

    private static func adaptive(light: UIColor, dark: UIColor) -> Color {
        Color(UIColor { trait in
            trait.userInterfaceStyle == .dark ? dark : light
        })
    }

    private static func hex(_ rgb: UInt32) -> UIColor {
        UIColor(
            red: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: 1
        )
    }
}

private extension Color {
    init(_ uiColor: UIColor) { self = Color(uiColor: uiColor) }
}
