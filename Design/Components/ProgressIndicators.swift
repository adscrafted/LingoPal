import SwiftUI

// MARK: - Circular Progress
struct CircularProgress: View {
    let progress: Double
    let lineWidth: CGFloat
    let color: Color
    var showLabel: Bool = true

    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .stroke(
                    color.opacity(0.2),
                    lineWidth: lineWidth
                )

            // Progress arc
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    color,
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .animation(ThemeAnimation.smooth, value: progress)

            // Label
            if showLabel {
                Text("\(Int(progress * 100))%")
                    .font(ThemeTypography.headline)
                    .foregroundColor(ThemeColors.text)
            }
        }
    }
}

// MARK: - Level Progress Ring
struct LevelProgressRing: View {
    let level: CEFRLevel
    let progress: Double
    let xp: Int
    let xpToNext: Int

    var body: some View {
        VStack(spacing: ThemeSpacing.sm) {
            ZStack {
                CircularProgress(
                    progress: progress,
                    lineWidth: 12,
                    color: ThemeColors.primary,
                    showLabel: false
                )
                .frame(width: 100, height: 100)

                VStack(spacing: 2) {
                    Text(level.rawValue)
                        .font(ThemeTypography.displaySmall)
                        .foregroundColor(ThemeColors.primary)

                    Text(level.displayName)
                        .font(ThemeTypography.caption)
                        .foregroundColor(ThemeColors.textSecondary)
                }
            }

            Text("\(xp) / \(xp + xpToNext) XP")
                .font(ThemeTypography.label)
                .foregroundColor(ThemeColors.textSecondary)
        }
    }
}

// MARK: - Streak Counter
struct StreakCounter: View {
    let count: Int
    let isActive: Bool

    var body: some View {
        HStack(spacing: ThemeSpacing.xs) {
            Image(systemName: "flame.fill")
                .foregroundColor(isActive ? ThemeColors.primary : ThemeColors.textTertiary)

            Text("\(count)")
                .font(ThemeTypography.headline)
                .foregroundColor(isActive ? ThemeColors.primary : ThemeColors.textTertiary)
        }
        .padding(.horizontal, ThemeSpacing.md)
        .padding(.vertical, ThemeSpacing.xs)
        .background(
            (isActive ? ThemeColors.primary : ThemeColors.textTertiary).opacity(0.1)
        )
        .cornerRadius(ThemeRadius.full)
    }
}

// MARK: - XP Badge
struct XPBadge: View {
    let amount: Int
    var isAnimated: Bool = false

    @State private var scale: CGFloat = 1.0

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .foregroundColor(ThemeColors.accent)
                .font(.caption)

            Text("+\(amount) XP")
                .font(ThemeTypography.label)
                .foregroundColor(ThemeColors.accent)
        }
        .padding(.horizontal, ThemeSpacing.sm)
        .padding(.vertical, 4)
        .background(ThemeColors.accent.opacity(0.15))
        .cornerRadius(ThemeRadius.sm)
        .scaleEffect(scale)
        .onAppear {
            if isAnimated {
                withAnimation(ThemeAnimation.bouncy) {
                    scale = 1.2
                }
                withAnimation(ThemeAnimation.smooth.delay(0.2)) {
                    scale = 1.0
                }
            }
        }
    }
}

// MARK: - Step Progress
struct StepProgress: View {
    let currentStep: Int
    let totalSteps: Int

    var body: some View {
        HStack(spacing: ThemeSpacing.xs) {
            ForEach(0..<totalSteps, id: \.self) { index in
                if index < currentStep {
                    // Completed step
                    Circle()
                        .fill(ThemeColors.success)
                        .frame(width: 24, height: 24)
                        .overlay(
                            Image(systemName: "checkmark")
                                .font(.caption2)
                                .foregroundColor(.white)
                        )
                } else if index == currentStep {
                    // Current step
                    Circle()
                        .fill(ThemeColors.primary)
                        .frame(width: 24, height: 24)
                        .overlay(
                            Text("\(index + 1)")
                                .font(ThemeTypography.labelSmall)
                                .foregroundColor(.white)
                        )
                } else {
                    // Upcoming step
                    Circle()
                        .stroke(ThemeColors.backgroundTertiary, lineWidth: 2)
                        .frame(width: 24, height: 24)
                        .overlay(
                            Text("\(index + 1)")
                                .font(ThemeTypography.labelSmall)
                                .foregroundColor(ThemeColors.textTertiary)
                        )
                }

                if index < totalSteps - 1 {
                    Rectangle()
                        .fill(index < currentStep ? ThemeColors.success : ThemeColors.backgroundTertiary)
                        .frame(height: 2)
                }
            }
        }
    }
}

// MARK: - Loading Dots
struct LoadingDots: View {
    @State private var animatingDot = 0

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(ThemeColors.primary)
                    .frame(width: 8, height: 8)
                    .scaleEffect(animatingDot == index ? 1.3 : 1.0)
                    .animation(
                        Animation.easeInOut(duration: 0.4)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.15),
                        value: animatingDot
                    )
            }
        }
        .onAppear {
            animatingDot = 2
        }
    }
}

// MARK: - Previews
#Preview("Progress Indicators") {
    VStack(spacing: 30) {
        CircularProgress(
            progress: 0.7,
            lineWidth: 10,
            color: ThemeColors.primary
        )
        .frame(width: 80, height: 80)

        LevelProgressRing(
            level: .a2,
            progress: 0.65,
            xp: 650,
            xpToNext: 350
        )

        HStack(spacing: 20) {
            StreakCounter(count: 7, isActive: true)
            StreakCounter(count: 0, isActive: false)
        }

        HStack(spacing: 10) {
            XPBadge(amount: 25)
            XPBadge(amount: 100, isAnimated: true)
        }

        StepProgress(currentStep: 2, totalSteps: 4)

        LoadingDots()
    }
    .padding()
    .background(ThemeColors.background)
}
