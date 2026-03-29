import SwiftUI
import StoreKit

struct PaywallView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var storeService = StoreService.shared

    var isModal: Bool = false

    @State private var selectedProduct: Product?
    @State private var isPurchasing = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showFeatures = false

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    ThemeColors.primary.opacity(0.05),
                    ThemeColors.background,
                    ThemeColors.secondary.opacity(0.05)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: ThemeSpacing.lg) {
                    // Header
                    if isModal {
                        HStack {
                            Spacer()
                            Button(action: { appState.dismissPaywall() }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(ThemeColors.textTertiary)
                            }
                        }
                        .padding(.horizontal, ThemeSpacing.lg)
                    }

                    // Hero section
                    VStack(spacing: ThemeSpacing.md) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 60))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [ThemeColors.accent, ThemeColors.primary],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )

                        Text("Unlock Full Access")
                            .font(ThemeTypography.displayMedium)
                            .foregroundColor(ThemeColors.text)

                        Text("Start your language learning journey today")
                            .font(ThemeTypography.body)
                            .foregroundColor(ThemeColors.textSecondary)
                    }
                    .padding(.top, ThemeSpacing.lg)

                    // Features list
                    VStack(spacing: ThemeSpacing.md) {
                        FeatureRow(icon: "bubble.left.and.bubble.right.fill", title: "Unlimited Conversations", description: "Practice with your AI tutor anytime")
                        FeatureRow(icon: "camera.fill", title: "Camera Practice", description: "Real-time face-to-face learning")
                        FeatureRow(icon: "rectangle.stack.fill", title: "Smart Flashcards", description: "Spaced repetition for better retention")
                        FeatureRow(icon: "chart.line.uptrend.xyaxis", title: "Progress Tracking", description: "Track your journey to fluency")
                        FeatureRow(icon: "globe", title: "5 Languages", description: "Spanish, French, German, Italian, Portuguese")
                    }
                    .padding(.horizontal, ThemeSpacing.lg)
                    .opacity(showFeatures ? 1 : 0)
                    .offset(y: showFeatures ? 0 : 20)

                    // Subscription options
                    VStack(spacing: ThemeSpacing.sm) {
                        if storeService.isLoading {
                            ProgressView()
                                .padding()
                        } else if storeService.products.isEmpty {
                            // Fallback display
                            VStack(spacing: ThemeSpacing.sm) {
                                PricingCard(
                                    title: "Weekly",
                                    price: "$6.99",
                                    period: "per week",
                                    savings: nil,
                                    badge: nil,
                                    isSelected: false,
                                    action: {}
                                )
                                PricingCard(
                                    title: "Monthly",
                                    price: "$12.99",
                                    period: "per month",
                                    savings: "Save 53%",
                                    badge: "Most Popular",
                                    isSelected: true,
                                    action: {}
                                )
                                PricingCard(
                                    title: "Annual",
                                    price: "$79.99",
                                    period: "per year",
                                    savings: "Save 78%",
                                    badge: "Best Value",
                                    isSelected: false,
                                    action: {}
                                )
                            }
                        } else {
                            ForEach(storeService.products, id: \.id) { product in
                                let productID = StoreService.ProductID(rawValue: product.id)
                                PricingCard(
                                    title: productID?.displayName ?? product.displayName,
                                    price: product.displayPrice,
                                    period: periodString(for: product),
                                    savings: productID?.savings,
                                    badge: productID?.badge,
                                    isSelected: selectedProduct?.id == product.id,
                                    action: {
                                        HapticFeedback.selection()
                                        withAnimation(ThemeAnimation.bouncy) {
                                            selectedProduct = product
                                        }
                                    }
                                )
                            }
                        }
                    }
                    .padding(.horizontal, ThemeSpacing.lg)

                    // Free trial info
                    if let product = selectedProduct,
                       let trialDuration = storeService.freeTrialDuration(for: product) {
                        HStack {
                            Image(systemName: "gift.fill")
                                .foregroundColor(ThemeColors.success)
                            Text("\(trialDuration) free trial")
                                .font(ThemeTypography.label)
                                .foregroundColor(ThemeColors.success)
                        }
                        .padding(.vertical, ThemeSpacing.sm)
                        .padding(.horizontal, ThemeSpacing.md)
                        .background(ThemeColors.success.opacity(0.1))
                        .cornerRadius(ThemeRadius.full)
                    }

                    // Subscribe button
                    Button(action: purchase) {
                        HStack {
                            if isPurchasing {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Start Learning")
                            }
                        }
                        .primaryButtonStyle()
                    }
                    .disabled(selectedProduct == nil || isPurchasing)
                    .padding(.horizontal, ThemeSpacing.lg)

                    // Restore purchases
                    Button(action: restore) {
                        Text("Restore Purchases")
                            .font(ThemeTypography.buttonSmall)
                            .foregroundColor(ThemeColors.textSecondary)
                    }

                    // Terms
                    VStack(spacing: 4) {
                        Text("Cancel anytime. Subscription auto-renews unless cancelled.")
                            .font(ThemeTypography.caption)
                            .foregroundColor(ThemeColors.textTertiary)

                        HStack(spacing: ThemeSpacing.md) {
                            Button("Terms of Service") {}
                                .font(ThemeTypography.caption)
                                .foregroundColor(ThemeColors.textSecondary)

                            Button("Privacy Policy") {}
                                .font(ThemeTypography.caption)
                                .foregroundColor(ThemeColors.textSecondary)
                        }
                    }
                    .padding(.bottom, ThemeSpacing.xl)
                }
            }
        }
        .onAppear {
            // Select monthly by default
            if let monthly = storeService.products.first(where: { $0.id.contains("monthly") }) {
                selectedProduct = monthly
            } else if storeService.products.count > 1 {
                selectedProduct = storeService.products[1] // Usually monthly is second
            }

            withAnimation(ThemeAnimation.smooth.delay(0.3)) {
                showFeatures = true
            }
        }
        .alert("Purchase Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    private func periodString(for product: Product) -> String {
        guard let subscription = product.subscription else { return "" }
        switch subscription.subscriptionPeriod.unit {
        case .week: return "per week"
        case .month: return "per month"
        case .year: return "per year"
        default: return ""
        }
    }

    private func purchase() {
        guard let product = selectedProduct else { return }

        HapticFeedback.medium()
        isPurchasing = true

        Task {
            do {
                if let _ = try await storeService.purchase(product) {
                    HapticFeedback.success()
                    appState.activateSubscription()
                }
            } catch {
                HapticFeedback.error()
                errorMessage = error.localizedDescription
                showError = true
            }
            isPurchasing = false
        }
    }

    private func restore() {
        HapticFeedback.light()
        Task {
            await storeService.restorePurchases()
            if storeService.hasActiveSubscription {
                HapticFeedback.success()
                appState.activateSubscription()
            }
        }
    }
}

// MARK: - Feature Row
struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: ThemeSpacing.md) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(ThemeColors.primary)
                .frame(width: 44, height: 44)
                .background(ThemeColors.primary.opacity(0.1))
                .cornerRadius(ThemeRadius.md)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(ThemeTypography.headline)
                    .foregroundColor(ThemeColors.text)

                Text(description)
                    .font(ThemeTypography.caption)
                    .foregroundColor(ThemeColors.textSecondary)
            }

            Spacer()
        }
    }
}

// MARK: - Pricing Card
struct PricingCard: View {
    let title: String
    let price: String
    let period: String
    let savings: String?
    let badge: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                // Badge
                if let badge = badge {
                    Text(badge)
                        .font(ThemeTypography.labelSmall)
                        .foregroundColor(.white)
                        .padding(.horizontal, ThemeSpacing.md)
                        .padding(.vertical, 4)
                        .background(
                            badge == "Best Value" ? ThemeColors.success : ThemeColors.primary
                        )
                        .cornerRadius(ThemeRadius.sm, corners: [.topLeft, .topRight])
                }

                // Content
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(ThemeTypography.headline)
                            .foregroundColor(ThemeColors.text)

                        if let savings = savings {
                            Text(savings)
                                .font(ThemeTypography.labelSmall)
                                .foregroundColor(ThemeColors.success)
                        }
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text(price)
                            .font(ThemeTypography.displaySmall)
                            .foregroundColor(isSelected ? ThemeColors.primary : ThemeColors.text)

                        Text(period)
                            .font(ThemeTypography.caption)
                            .foregroundColor(ThemeColors.textSecondary)
                    }

                    // Selection indicator
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(isSelected ? ThemeColors.primary : ThemeColors.textTertiary)
                        .font(.title2)
                }
                .padding(ThemeSpacing.md)
            }
            .background(
                RoundedRectangle(cornerRadius: ThemeRadius.md)
                    .fill(isSelected ? ThemeColors.primary.opacity(0.05) : ThemeColors.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: ThemeRadius.md)
                    .stroke(isSelected ? ThemeColors.primary : ThemeColors.backgroundTertiary, lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Corner Radius Extension
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

#Preview {
    PaywallView()
        .environmentObject(AppState())
}
