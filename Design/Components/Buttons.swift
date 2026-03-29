import SwiftUI

// MARK: - Primary Button
struct PrimaryButton: View {
    let title: String
    let icon: String?
    let isLoading: Bool
    let action: () -> Void

    init(
        title: String,
        icon: String? = nil,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.isLoading = isLoading
        self.action = action
    }

    var body: some View {
        Button(action: {
            HapticFeedback.medium()
            action()
        }) {
            HStack(spacing: ThemeSpacing.sm) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    if let icon = icon {
                        Image(systemName: icon)
                    }
                    Text(title)
                }
            }
            .font(ThemeTypography.button)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, ThemeSpacing.md)
            .background(
                LinearGradient(
                    colors: [ThemeColors.primary, ThemeColors.primaryDark],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(ThemeRadius.full)
            .shadow(
                color: ThemeColors.primary.opacity(0.3),
                radius: 8,
                x: 0,
                y: 4
            )
        }
        .disabled(isLoading)
    }
}

// MARK: - Secondary Button
struct SecondaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void

    init(title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: {
            HapticFeedback.light()
            action()
        }) {
            HStack(spacing: ThemeSpacing.sm) {
                if let icon = icon {
                    Image(systemName: icon)
                }
                Text(title)
            }
            .font(ThemeTypography.button)
            .foregroundColor(ThemeColors.primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, ThemeSpacing.md)
            .background(ThemeColors.primary.opacity(0.1))
            .cornerRadius(ThemeRadius.full)
        }
    }
}

// MARK: - Icon Button
struct IconButton: View {
    let icon: String
    let size: CGFloat
    let color: Color
    let backgroundColor: Color
    let action: () -> Void

    init(
        icon: String,
        size: CGFloat = 44,
        color: Color = ThemeColors.text,
        backgroundColor: Color = ThemeColors.cardBackground,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.size = size
        self.color = color
        self.backgroundColor = backgroundColor
        self.action = action
    }

    var body: some View {
        Button(action: {
            HapticFeedback.light()
            action()
        }) {
            Image(systemName: icon)
                .font(.system(size: size * 0.4))
                .foregroundColor(color)
                .frame(width: size, height: size)
                .background(backgroundColor)
                .clipShape(Circle())
        }
    }
}

// MARK: - Floating Action Button
struct FloatingActionButton: View {
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: {
            HapticFeedback.medium()
            action()
        }) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
                .background(
                    LinearGradient(
                        colors: [ThemeColors.primary, ThemeColors.primaryDark],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(Circle())
                .shadow(
                    color: ThemeColors.primary.opacity(0.4),
                    radius: 12,
                    x: 0,
                    y: 6
                )
        }
    }
}

// MARK: - Chip Button
struct ChipButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: {
            HapticFeedback.selection()
            action()
        }) {
            Text(title)
                .font(ThemeTypography.label)
                .foregroundColor(isSelected ? .white : ThemeColors.text)
                .padding(.horizontal, ThemeSpacing.md)
                .padding(.vertical, ThemeSpacing.xs)
                .background(isSelected ? ThemeColors.primary : ThemeColors.backgroundSecondary)
                .cornerRadius(ThemeRadius.full)
        }
    }
}

// MARK: - Previews
#Preview("Primary Button") {
    VStack(spacing: 20) {
        PrimaryButton(title: "Get Started", icon: "arrow.right") {}
        PrimaryButton(title: "Loading...", isLoading: true) {}
        SecondaryButton(title: "Learn More", icon: "info.circle") {}
    }
    .padding()
}
