import SwiftUI

// MARK: - Confetti View
struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []
    let colors: [Color] = [
        ThemeColors.primary,
        ThemeColors.secondary,
        ThemeColors.accent,
        ThemeColors.success,
        ThemeColors.portuguese
    ]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles) { particle in
                    ConfettiPiece(
                        particle: particle,
                        screenSize: geometry.size
                    )
                }
            }
            .onAppear {
                generateParticles(in: geometry.size)
            }
        }
        .allowsHitTesting(false)
    }

    private func generateParticles(in size: CGSize) {
        particles = (0..<50).map { _ in
            ConfettiParticle(
                x: CGFloat.random(in: 0...size.width),
                color: colors.randomElement() ?? ThemeColors.primary,
                rotation: Double.random(in: 0...360),
                scale: CGFloat.random(in: 0.5...1.0),
                delay: Double.random(in: 0...0.5)
            )
        }
    }
}

struct ConfettiParticle: Identifiable {
    let id = UUID()
    let x: CGFloat
    let color: Color
    let rotation: Double
    let scale: CGFloat
    let delay: Double
}

struct ConfettiPiece: View {
    let particle: ConfettiParticle
    let screenSize: CGSize

    @State private var y: CGFloat = -50
    @State private var opacity: Double = 1
    @State private var rotationAngle: Double = 0

    var body: some View {
        Rectangle()
            .fill(particle.color)
            .frame(width: 10 * particle.scale, height: 15 * particle.scale)
            .rotationEffect(.degrees(rotationAngle))
            .position(x: particle.x, y: y)
            .opacity(opacity)
            .onAppear {
                withAnimation(
                    Animation.linear(duration: 3)
                        .delay(particle.delay)
                ) {
                    y = screenSize.height + 100
                    rotationAngle = particle.rotation + 720
                }

                withAnimation(
                    Animation.linear(duration: 1)
                        .delay(particle.delay + 2)
                ) {
                    opacity = 0
                }
            }
    }
}

// MARK: - Celebration Overlay
struct CelebrationOverlay: View {
    let title: String
    let subtitle: String
    let xpEarned: Int
    let onDismiss: () -> Void

    @State private var showContent = false
    @State private var showConfetti = false

    var body: some View {
        ZStack {
            // Background
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            // Confetti
            if showConfetti {
                ConfettiView()
            }

            // Content
            VStack(spacing: ThemeSpacing.lg) {
                // Trophy
                Image(systemName: "trophy.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [ThemeColors.accent, ThemeColors.accentDark],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .scaleEffect(showContent ? 1 : 0.5)
                    .opacity(showContent ? 1 : 0)

                VStack(spacing: ThemeSpacing.sm) {
                    Text(title)
                        .font(ThemeTypography.displayMedium)
                        .foregroundColor(.white)

                    Text(subtitle)
                        .font(ThemeTypography.body)
                        .foregroundColor(.white.opacity(0.8))
                }
                .opacity(showContent ? 1 : 0)
                .offset(y: showContent ? 0 : 20)

                // XP earned
                XPBadge(amount: xpEarned, isAnimated: true)
                    .scaleEffect(1.3)
                    .opacity(showContent ? 1 : 0)

                // Dismiss button
                Button(action: onDismiss) {
                    Text("Continue")
                        .font(ThemeTypography.button)
                        .foregroundColor(ThemeColors.accent)
                        .padding(.horizontal, ThemeSpacing.xl)
                        .padding(.vertical, ThemeSpacing.md)
                        .background(Color.white)
                        .cornerRadius(ThemeRadius.full)
                }
                .opacity(showContent ? 1 : 0)
                .offset(y: showContent ? 0 : 20)
            }
            .padding(ThemeSpacing.xl)
        }
        .onAppear {
            HapticFeedback.success()

            withAnimation(ThemeAnimation.bouncy.delay(0.2)) {
                showContent = true
            }

            withAnimation(.easeIn(duration: 0.3).delay(0.3)) {
                showConfetti = true
            }
        }
    }
}

// MARK: - Pulse Animation
struct PulseView: View {
    let color: Color
    @State private var animate = false

    var body: some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.3))
                .scaleEffect(animate ? 1.5 : 1.0)
                .opacity(animate ? 0 : 0.5)

            Circle()
                .fill(color.opacity(0.2))
                .scaleEffect(animate ? 1.3 : 1.0)
                .opacity(animate ? 0 : 0.7)

            Circle()
                .fill(color)
        }
        .onAppear {
            withAnimation(
                Animation.easeOut(duration: 1.5)
                    .repeatForever(autoreverses: false)
            ) {
                animate = true
            }
        }
    }
}

// MARK: - Shimmer Effect
struct ShimmerView: View {
    @State private var phase: CGFloat = 0

    var body: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.clear,
                Color.white.opacity(0.5),
                Color.clear
            ]),
            startPoint: .init(x: -1 + phase, y: 0),
            endPoint: .init(x: phase, y: 0)
        )
        .onAppear {
            withAnimation(
                Animation.linear(duration: 1.5)
                    .repeatForever(autoreverses: false)
            ) {
                phase = 2
            }
        }
    }
}

extension View {
    func shimmer() -> some View {
        self.overlay(ShimmerView())
    }
}

// MARK: - Previews
#Preview("Celebration") {
    CelebrationOverlay(
        title: "Lesson Complete!",
        subtitle: "You're making great progress",
        xpEarned: 50
    ) {}
}
