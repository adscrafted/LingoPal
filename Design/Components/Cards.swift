import SwiftUI

// MARK: - Base Card
struct CardView<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .background(ThemeColors.cardBackground)
            .cornerRadius(ThemeRadius.lg)
            .shadow(
                color: ThemeShadow.medium.color,
                radius: ThemeShadow.medium.radius,
                x: 0,
                y: ThemeShadow.medium.y
            )
    }
}

// MARK: - Info Card
struct InfoCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color

    var body: some View {
        HStack(spacing: ThemeSpacing.md) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 50, height: 50)
                .background(color.opacity(0.15))
                .cornerRadius(ThemeRadius.md)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(ThemeTypography.headline)
                    .foregroundColor(ThemeColors.text)

                Text(subtitle)
                    .font(ThemeTypography.body)
                    .foregroundColor(ThemeColors.textSecondary)
            }

            Spacer()
        }
        .padding(ThemeSpacing.md)
        .background(ThemeColors.cardBackground)
        .cornerRadius(ThemeRadius.lg)
        .shadow(
            color: ThemeShadow.small.color,
            radius: ThemeShadow.small.radius,
            x: 0,
            y: ThemeShadow.small.y
        )
    }
}

// MARK: - Achievement Card
struct AchievementCard: View {
    let icon: String
    let title: String
    let description: String
    let progress: Double
    let isUnlocked: Bool

    var body: some View {
        VStack(spacing: ThemeSpacing.md) {
            ZStack {
                Circle()
                    .fill(isUnlocked ? ThemeColors.accent.opacity(0.2) : ThemeColors.backgroundTertiary)
                    .frame(width: 80, height: 80)

                Image(systemName: icon)
                    .font(.system(size: 35))
                    .foregroundColor(isUnlocked ? ThemeColors.accent : ThemeColors.textTertiary)
            }

            VStack(spacing: 4) {
                Text(title)
                    .font(ThemeTypography.headline)
                    .foregroundColor(isUnlocked ? ThemeColors.text : ThemeColors.textSecondary)

                Text(description)
                    .font(ThemeTypography.caption)
                    .foregroundColor(ThemeColors.textSecondary)
                    .multilineTextAlignment(.center)
            }

            if !isUnlocked && progress > 0 {
                ProgressView(value: progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: ThemeColors.accent))
                    .frame(width: 100)
            }
        }
        .padding(ThemeSpacing.lg)
        .frame(width: 160)
        .background(ThemeColors.cardBackground)
        .cornerRadius(ThemeRadius.lg)
        .shadow(
            color: ThemeShadow.small.color,
            radius: ThemeShadow.small.radius,
            x: 0,
            y: ThemeShadow.small.y
        )
        .opacity(isUnlocked ? 1 : 0.7)
    }
}

// MARK: - Notification Card
struct NotificationCard: View {
    let icon: String
    let title: String
    let message: String
    let type: NotificationType

    enum NotificationType {
        case success, warning, error, info

        var color: Color {
            switch self {
            case .success: return ThemeColors.success
            case .warning: return ThemeColors.warning
            case .error: return ThemeColors.error
            case .info: return ThemeColors.secondary
            }
        }
    }

    var body: some View {
        HStack(spacing: ThemeSpacing.md) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(type.color)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(ThemeTypography.headline)
                    .foregroundColor(ThemeColors.text)

                Text(message)
                    .font(ThemeTypography.body)
                    .foregroundColor(ThemeColors.textSecondary)
            }

            Spacer()
        }
        .padding(ThemeSpacing.md)
        .background(type.color.opacity(0.1))
        .overlay(
            Rectangle()
                .fill(type.color)
                .frame(width: 4),
            alignment: .leading
        )
        .cornerRadius(ThemeRadius.md)
    }
}

// MARK: - Gradient Card
struct GradientCard<Content: View>: View {
    let colors: [Color]
    let content: Content

    init(colors: [Color], @ViewBuilder content: () -> Content) {
        self.colors = colors
        self.content = content()
    }

    var body: some View {
        content
            .background(
                LinearGradient(
                    colors: colors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(ThemeRadius.lg)
            .shadow(
                color: colors.first?.opacity(0.3) ?? ThemeShadow.medium.color,
                radius: 12,
                x: 0,
                y: 6
            )
    }
}

// MARK: - Previews
#Preview("Cards") {
    ScrollView {
        VStack(spacing: 20) {
            InfoCard(
                icon: "flame.fill",
                title: "5 Day Streak",
                subtitle: "Keep it up!",
                color: ThemeColors.primary
            )

            AchievementCard(
                icon: "star.fill",
                title: "First Steps",
                description: "Complete your first lesson",
                progress: 0,
                isUnlocked: true
            )

            NotificationCard(
                icon: "checkmark.circle.fill",
                title: "Great job!",
                message: "You've completed today's goal",
                type: .success
            )
        }
        .padding()
    }
    .background(ThemeColors.background)
}
