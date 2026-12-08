import Foundation; import StoreKit; import Combine
final class StoreManager: ObservableObject {
    static let shared = StoreManager()
    @Published var products: [Product] = []; @Published var purchasedProducts: Set<String> = []
    @Published var subscriptionStatus: SubscriptionStatus = .unknown; @Published var isLoading = false
    private var updates: Task<Void, Never>?; private var cancellables = Set<AnyCancellable>()
    private init() { updates = observeTransactionUpdates() }
    deinit { updates?.cancel() }
    
    func loadProducts() async {
        isLoading = true; defer { isLoading = false }
        do {
            let productIDs = ["com.yourname.meditate.premium.monthly", "com.yourname.meditate.premium.yearly", "com.yourname.meditate.premium.lifetime"]
            products = try await Product.products(for: productIDs)
            await updateSubscriptionStatus()
        } catch { print("Failed to load products: \(error)") }
    }
    
    func purchase(_ product: Product) async throws -> Transaction? {
        let result = try await product.purchase()
        switch result {
        case .success(let verification): let transaction = try checkVerified(verification); await transaction.finish(); await updateSubscriptionStatus(); return transaction
        case .userCancelled: return nil; case .pending: return nil; @unknown default: return nil
        }
    }
    func restorePurchases() async { try? await AppStore.sync(); await updateSubscriptionStatus() }
    
    private func observeTransactionUpdates() -> Task<Void, Never> {
        Task.detached { [weak self] in for await result in Transaction.updates { if let self = self { await self.handleTransactionUpdate(result) } } }
    }
    
    private func handleTransactionUpdate(_ result: VerificationResult<Transaction>) async {
        do { let transaction = try checkVerified(result); await transaction.finish(); await updateSubscriptionStatus() } catch { print("Transaction update error: \(error)") }
    }
    
    private func updateSubscriptionStatus() async {
        var hasActiveSubscription = false
        for await result in Transaction.currentEntitlements {
            do { let transaction = try checkVerified(result)
                if transaction.productID.contains("premium") {
                    if let expirationDate = transaction.expirationDate { if expirationDate > Date() { hasActiveSubscription = true } }
                    else if transaction.productID.contains("lifetime") { hasActiveSubscription = true }
                }
            } catch { print("Entitlement verification error: \(error)") }
        }
        await MainActor.run { self.subscriptionStatus = hasActiveSubscription ? .active : .expired }
    }
    
    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result { case .unverified(_, let error): throw error; case .verified(let value): return value }
    }
}

enum SubscriptionStatus { case unknown, active, expired, gracePeriod, billingRetry }