import SwiftUI

struct SplashView: View {
    @EnvironmentObject var appState: AppState

    @State private var logoScale: CGFloat = 0.5
    @State private var logoOpacity: Double = 0
    @State private var taglineOpacity: Double = 0
    @State private var showParticles = false

    var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: [
                    ThemeColors.primary.opacity(0.1),
                    ThemeColors.background,
                    ThemeColors.secondary.opacity(0.1)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Floating particles
            if showParticles {
                FloatingParticles()
            }

            VStack(spacing: ThemeSpacing.lg) {
                Spacer()

                // Logo
                VStack(spacing: ThemeSpacing.md) {
                    ZStack {
                        // Glow effect
                        Circle()
                            .fill(ThemeColors.primary.opacity(0.2))
                            .frame(width: 160, height: 160)
                            .blur(radius: 30)

                        // Logo icon
                        Image(systemName: "bubble.left.and.bubble.right.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [ThemeColors.primary, ThemeColors.secondary],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)

                    Text("LingoPal")
                        .font(ThemeTypography.displayLarge)
                        .foregroundColor(ThemeColors.text)
                        .opacity(logoOpacity)
                }

                // Tagline
                Text("Learn by Talking")
                    .font(ThemeTypography.headline)
                    .foregroundColor(ThemeColors.textSecondary)
                    .opacity(taglineOpacity)

                Spacer()

                // Loading indicator
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: ThemeColors.primary))
                    .scaleEffect(1.2)
                    .opacity(taglineOpacity)

                Spacer()
                    .frame(height: 100)
            }
        }
        .onAppear {
            startAnimations()
        }
    }

    private func startAnimations() {
        // Logo animation
        withAnimation(ThemeAnimation.bouncy.delay(0.2)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }

        // Tagline fade in
        withAnimation(ThemeAnimation.smooth.delay(0.6)) {
            taglineOpacity = 1.0
        }

        // Particles
        withAnimation(.easeIn(duration: 0.5).delay(0.4)) {
            showParticles = true
        }

        // Navigate after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            if appState.user == nil {
                appState.navigate(to: .onboarding)
            }
        }
    }
}

// MARK: - Floating Particles
struct FloatingParticles: View {
    let particleCount = 15

    var body: some View {
        GeometryReader { geometry in
            ForEach(0..<particleCount, id: \.self) { index in
                ParticleView(
                    size: CGFloat.random(in: 4...12),
                    color: index % 2 == 0 ? ThemeColors.primary : ThemeColors.secondary,
                    position: CGPoint(
                        x: CGFloat.random(in: 0...geometry.size.width),
                        y: CGFloat.random(in: 0...geometry.size.height)
                    ),
                    delay: Double(index) * 0.1
                )
            }
        }
    }
}

struct ParticleView: View {
    let size: CGFloat
    let color: Color
    let position: CGPoint
    let delay: Double

    @State private var opacity: Double = 0
    @State private var offset: CGFloat = 0

    var body: some View {
        Circle()
            .fill(color.opacity(0.3))
            .frame(width: size, height: size)
            .position(position)
            .offset(y: offset)
            .opacity(opacity)
            .onAppear {
                withAnimation(
                    Animation.easeInOut(duration: 3)
                        .repeatForever(autoreverses: true)
                        .delay(delay)
                ) {
                    offset = -20
                    opacity = 0.6
                }
            }
    }
}

#Preview {
    SplashView()
        .environmentObject(AppState())
}
