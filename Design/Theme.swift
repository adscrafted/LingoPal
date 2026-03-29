import SwiftUI
import UIKit

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Theme Colors
struct ThemeColors {
    // Primary: Energetic Coral
    static let primary = Color(hex: "#FF6B6B")
    static let primaryLight = Color(hex: "#FF8E8E")
    static let primaryDark = Color(hex: "#E85555")

    // Secondary: Ocean Blue
    static let secondary = Color(hex: "#4ECDC4")
    static let secondaryLight = Color(hex: "#7EDDD6")
    static let secondaryDark = Color(hex: "#3DBDB5")

    // Accent: Sunny Yellow
    static let accent = Color(hex: "#FFE66D")
    static let accentLight = Color(hex: "#FFED99")
    static let accentDark = Color(hex: "#E6CF5A")

    // Background: Warm Off-White
    static let background = Color(hex: "#FFF9F0")
    static let backgroundSecondary = Color(hex: "#FFF5E6")
    static let backgroundTertiary = Color(hex: "#FFEFD6")

    // Success: Fresh Green
    static let success = Color(hex: "#7BC74D")
    static let successLight = Color(hex: "#9DD676")
    static let successDark = Color(hex: "#68B03E")

    // Warning: Orange
    static let warning = Color(hex: "#FFA94D")

    // Error: Red
    static let error = Color(hex: "#FF5252")

    // Text Colors
    static let text = Color(hex: "#2C3E50")
    static let textSecondary = Color(hex: "#5D6D7E")
    static let textTertiary = Color(hex: "#95A5A6")
    static let textOnPrimary = Color.white

    // Card & Surface
    static let cardBackground = Color.white
    static let cardShadow = Color.black.opacity(0.08)

    // Language Colors
    static let spanish = Color(hex: "#FF6B6B")
    static let french = Color(hex: "#4ECDC4")
    static let german = Color(hex: "#FFE66D")
    static let italian = Color(hex: "#7BC74D")
    static let portuguese = Color(hex: "#9B59B6")
}

// MARK: - Typography
struct ThemeTypography {
    // Display - SF Pro Rounded for playful feel
    static let displayLarge = Font.system(size: 34, weight: .bold, design: .rounded)
    static let displayMedium = Font.system(size: 28, weight: .bold, design: .rounded)
    static let displaySmall = Font.system(size: 24, weight: .bold, design: .rounded)

    // Headlines
    static let headline = Font.system(size: 20, weight: .semibold, design: .rounded)
    static let subheadline = Font.system(size: 17, weight: .semibold, design: .rounded)

    // Body - SF Pro Text for readability
    static let bodyLarge = Font.system(size: 17, weight: .regular, design: .default)
    static let body = Font.system(size: 15, weight: .regular, design: .default)
    static let bodySmall = Font.system(size: 13, weight: .regular, design: .default)

    // Labels
    static let labelLarge = Font.system(size: 15, weight: .medium, design: .rounded)
    static let label = Font.system(size: 13, weight: .medium, design: .rounded)
    static let labelSmall = Font.system(size: 11, weight: .medium, design: .rounded)

    // Caption
    static let caption = Font.system(size: 12, weight: .regular, design: .default)
    static let captionBold = Font.system(size: 12, weight: .semibold, design: .rounded)

    // Button
    static let button = Font.system(size: 17, weight: .semibold, design: .rounded)
    static let buttonSmall = Font.system(size: 15, weight: .semibold, design: .rounded)
}

// MARK: - Spacing
struct ThemeSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
    static let xxxl: CGFloat = 64
}

// MARK: - Border Radius
struct ThemeRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let full: CGFloat = 100
}

// MARK: - Shadows
struct ThemeShadow {
    static let small = Shadow(color: ThemeColors.cardShadow, radius: 4, x: 0, y: 2)
    static let medium = Shadow(color: ThemeColors.cardShadow, radius: 8, x: 0, y: 4)
    static let large = Shadow(color: ThemeColors.cardShadow, radius: 16, x: 0, y: 8)
}

struct Shadow {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

// MARK: - Animation Presets
struct ThemeAnimation {
    static let bouncy = Animation.spring(response: 0.5, dampingFraction: 0.6, blendDuration: 0)
    static let smooth = Animation.easeInOut(duration: 0.3)
    static let quick = Animation.easeOut(duration: 0.2)
    static let slow = Animation.easeInOut(duration: 0.5)
    static let springy = Animation.spring(response: 0.4, dampingFraction: 0.7, blendDuration: 0)

    // Stagger delay for list animations
    static func stagger(index: Int, baseDelay: Double = 0.05) -> Animation {
        .spring(response: 0.5, dampingFraction: 0.7).delay(Double(index) * baseDelay)
    }
}

// MARK: - View Extensions
extension View {
    func cardStyle() -> some View {
        self
            .background(ThemeColors.cardBackground)
            .cornerRadius(ThemeRadius.lg)
            .shadow(
                color: ThemeShadow.medium.color,
                radius: ThemeShadow.medium.radius,
                x: ThemeShadow.medium.x,
                y: ThemeShadow.medium.y
            )
    }

    func primaryButtonStyle() -> some View {
        self
            .font(ThemeTypography.button)
            .foregroundColor(ThemeColors.textOnPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, ThemeSpacing.md)
            .background(ThemeColors.primary)
            .cornerRadius(ThemeRadius.full)
    }

    func secondaryButtonStyle() -> some View {
        self
            .font(ThemeTypography.button)
            .foregroundColor(ThemeColors.primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, ThemeSpacing.md)
            .background(ThemeColors.primary.opacity(0.1))
            .cornerRadius(ThemeRadius.full)
    }

    func inputFieldStyle() -> some View {
        self
            .font(ThemeTypography.body)
            .padding(ThemeSpacing.md)
            .background(ThemeColors.backgroundSecondary)
            .cornerRadius(ThemeRadius.md)
    }
}

// MARK: - Haptic Feedback
struct HapticFeedback {
    static func light() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    static func medium() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    static func heavy() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }

    static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    static func error() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
    }

    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
}
