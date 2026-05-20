import SwiftUI

enum BlunrTheme {
    static let background = Color(red: 0.04, green: 0.03, blue: 0.04)
    static let backgroundSecondary = Color(red: 0.11, green: 0.05, blue: 0.08)
    static let backgroundTertiary = Color(red: 0.18, green: 0.08, blue: 0.11)
    static let surface = Color.white.opacity(0.07)
    static let surfaceElevated = Color.white.opacity(0.1)
    static let border = Color.white.opacity(0.14)
    static let textPrimary = Color(red: 0.97, green: 0.94, blue: 0.93)
    static let textSecondary = Color(red: 0.74, green: 0.70, blue: 0.72)
    static let textMuted = Color(red: 0.54, green: 0.49, blue: 0.52)
    static let ruby = Color(red: 0.74, green: 0.1, blue: 0.2)
    static let rubyBright = Color(red: 0.91, green: 0.24, blue: 0.33)
    static let blush = Color(red: 0.88, green: 0.59, blue: 0.67)
    static let success = Color(red: 0.4, green: 0.82, blue: 0.65)
    static let warning = Color(red: 0.93, green: 0.66, blue: 0.38)

    static let primaryGradient = LinearGradient(
        colors: [rubyBright, ruby],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let surfaceGradient = LinearGradient(
        colors: [Color.white.opacity(0.12), Color.white.opacity(0.05)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static func displayFont(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    static func bodyFont(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
}
