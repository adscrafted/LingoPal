import Foundation
import StoreKit

// MARK: - Store Service (StoreKit 2)
@MainActor
class StoreService: ObservableObject {
    static let shared = StoreService()

    // MARK: - Product IDs
    enum ProductID: String, CaseIterable {
        case weekly = "com.lingopal.weekly"
        case monthly = "com.lingopal.monthly"
        case annual = "com.lingopal.annual"

        var displayName: String {
            switch self {
            case .weekly: return "Weekly"
            case .monthly: return "Monthly"
            case .annual: return "Annual"
            }
        }

        var description: String {
            switch self {
            case .weekly: return "Billed weekly"
            case .monthly: return "Billed monthly"
            case .annual: return "Billed annually"
            }
        }

        var badge: String? {
            switch self {
            case .weekly: return nil
            case .monthly: return "Most Popular"
            case .annual: return "Best Value"
            }
        }

        var savings: String? {
            switch self {
            case .weekly: return nil
            case .monthly: return "Save 53%"
            case .annual: return "Save 78%"
            }
        }
    }

    // MARK: - Published Properties
    @Published private(set) var products: [Product] = []
    @Published private(set) var purchasedSubscriptions: Set<String> = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    // MARK: - Computed Properties
    var hasActiveSubscription: Bool {
        !purchasedSubscriptions.isEmpty
    }

    var activeProduct: Product? {
        products.first { purchasedSubscriptions.contains($0.id) }
    }

    // MARK: - Private Properties
    private var updateListenerTask: Task<Void, Error>?

    init() {
        updateListenerTask = listenForTransactions()
        Task {
            await loadProducts()
            await updatePurchasedSubscriptions()
        }
    }

    deinit {
        updateListenerTask?.cancel()
    }

    // MARK: - Load Products
    func loadProducts() async {
        isLoading = true
        errorMessage = nil

        do {
            let productIDs = ProductID.allCases.map { $0.rawValue }
            products = try await Product.products(for: productIDs)
                .sorted { product1, product2 in
                    // Sort by price (weekly < monthly < annual)
                    product1.price < product2.price
                }
            isLoading = false
        } catch {
            errorMessage = "Failed to load products: \(error.localizedDescription)"
            isLoading = false
        }
    }

    // MARK: - Purchase
    func purchase(_ product: Product) async throws -> Transaction? {
        isLoading = true
        errorMessage = nil

        do {
            let result = try await product.purchase()

            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await updatePurchasedSubscriptions()
                await transaction.finish()
                isLoading = false
                return transaction

            case .userCancelled:
                isLoading = false
                return nil

            case .pending:
                isLoading = false
                errorMessage = "Purchase is pending approval"
                return nil

            @unknown default:
                isLoading = false
                return nil
            }
        } catch {
            isLoading = false
            errorMessage = "Purchase failed: \(error.localizedDescription)"
            throw error
        }
    }

    // MARK: - Restore Purchases
    func restorePurchases() async {
        isLoading = true
        errorMessage = nil

        do {
            try await AppStore.sync()
            await updatePurchasedSubscriptions()
            isLoading = false

            if purchasedSubscriptions.isEmpty {
                errorMessage = "No purchases to restore"
            }
        } catch {
            isLoading = false
            errorMessage = "Restore failed: \(error.localizedDescription)"
        }
    }

    // MARK: - Update Purchased Subscriptions
    func updatePurchasedSubscriptions() async {
        var purchased: Set<String> = []

        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)

                if transaction.productType == .autoRenewable {
                    purchased.insert(transaction.productID)
                }
            } catch {
                print("Transaction verification failed: \(error)")
            }
        }

        purchasedSubscriptions = purchased
    }

    // MARK: - Transaction Listener
    private func listenForTransactions() -> Task<Void, Error> {
        Task.detached {
            for await result in Transaction.updates {
                do {
                    let transaction = try await self.checkVerified(result)
                    await self.updatePurchasedSubscriptions()
                    await transaction.finish()
                } catch {
                    print("Transaction update failed: \(error)")
                }
            }
        }
    }

    // MARK: - Verification
    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.verificationFailed
        case .verified(let safe):
            return safe
        }
    }

    // MARK: - Product Helpers
    func product(for id: ProductID) -> Product? {
        products.first { $0.id == id.rawValue }
    }

    func isPurchased(_ productID: String) -> Bool {
        purchasedSubscriptions.contains(productID)
    }

    func formattedPrice(for product: Product) -> String {
        product.displayPrice
    }

    func pricePerWeek(for product: Product) -> String? {
        guard let subscription = product.subscription else { return nil }

        let weeksInPeriod: Decimal
        switch subscription.subscriptionPeriod.unit {
        case .week:
            weeksInPeriod = Decimal(subscription.subscriptionPeriod.value)
        case .month:
            weeksInPeriod = Decimal(subscription.subscriptionPeriod.value) * 4
        case .year:
            weeksInPeriod = Decimal(subscription.subscriptionPeriod.value) * 52
        default:
            return nil
        }

        let pricePerWeek = product.price / weeksInPeriod
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = product.priceFormatStyle.locale

        return formatter.string(from: pricePerWeek as NSDecimalNumber)
    }

    // MARK: - Free Trial
    func hasFreeTrial(for product: Product) -> Bool {
        guard let subscription = product.subscription,
              let introOffer = subscription.introductoryOffer else {
            return false
        }
        return introOffer.paymentMode == .freeTrial
    }

    func freeTrialDuration(for product: Product) -> String? {
        guard let subscription = product.subscription,
              let introOffer = subscription.introductoryOffer,
              introOffer.paymentMode == .freeTrial else {
            return nil
        }

        let period = introOffer.period
        switch period.unit {
        case .day:
            return "\(period.value) day\(period.value > 1 ? "s" : "")"
        case .week:
            return "\(period.value) week\(period.value > 1 ? "s" : "")"
        case .month:
            return "\(period.value) month\(period.value > 1 ? "s" : "")"
        case .year:
            return "\(period.value) year\(period.value > 1 ? "s" : "")"
        @unknown default:
            return nil
        }
    }
}

// MARK: - Store Errors
enum StoreError: LocalizedError {
    case verificationFailed
    case purchaseFailed
    case productNotFound

    var errorDescription: String? {
        switch self {
        case .verificationFailed:
            return "Transaction verification failed"
        case .purchaseFailed:
            return "Purchase failed"
        case .productNotFound:
            return "Product not found"
        }
    }
}

// MARK: - Subscription Info
struct SubscriptionInfo {
    let productID: String
    let expirationDate: Date?
    let isActive: Bool
    let willAutoRenew: Bool

    var daysRemaining: Int? {
        guard let expiration = expirationDate else { return nil }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: expiration).day
        return days
    }
}
