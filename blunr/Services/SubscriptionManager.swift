import Combine
import Foundation
import StoreKit

enum SubscriptionPurchaseOutcome {
    case purchased(SubscriptionStatus)
    case pending
    case cancelled
}

enum SubscriptionManagerError: LocalizedError {
    case productsUnavailable
    case verificationFailed
    case unknownPurchase

    var errorDescription: String? {
        switch self {
        case .productsUnavailable:
            return L10n.Premium.productsUnavailable.localized
        case .verificationFailed, .unknownPurchase:
            return L10n.Premium.purchaseFailed.localized
        }
    }
}

@MainActor
final class SubscriptionManager: ObservableObject {
    @Published private(set) var products: [Product] = []
    @Published private(set) var activeStatus: SubscriptionStatus = .free
    @Published private(set) var hasLoadedEntitlements = false
    @Published private(set) var isLoadingProducts = false
    @Published private(set) var isPurchasing = false
    @Published private(set) var isRestoring = false
    @Published var errorMessage: String?
    @Published var infoMessage: String?

    var onStatusChange: (@MainActor (SubscriptionStatus) async -> Void)?

    private var hasPrepared = false
    private var updatesTask: Task<Void, Never>?

    deinit {
        updatesTask?.cancel()
    }

    func prepare() async {
        guard !hasPrepared else { return }
        hasPrepared = true
        updatesTask = listenForTransactions()
        await loadProducts()
        _ = await refreshEntitlements()
    }

    func loadProducts() async {
        guard !isLoadingProducts else { return }
        isLoadingProducts = true
        defer { isLoadingProducts = false }

        do {
            let loaded = try await Product.products(for: [
                PremiumConfiguration.monthlyProductID,
                PremiumConfiguration.yearlyProductID
            ])
            products = loaded.sorted { lhs, rhs in
                (SubscriptionStatus.from(productID: lhs.id)?.rank ?? 0) < (SubscriptionStatus.from(productID: rhs.id)?.rank ?? 0)
            }
        } catch {
            products = []
        }
    }

    @discardableResult
    func refreshEntitlements() async -> SubscriptionStatus {
        var statuses: [SubscriptionStatus] = []

        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            guard transaction.revocationDate == nil else { continue }
            if let status = SubscriptionStatus.from(productID: transaction.productID) {
                statuses.append(status)
            }
        }

        hasLoadedEntitlements = true
        let nextStatus = SubscriptionStatus.bestActiveStatus(from: statuses)
        if nextStatus != activeStatus {
            activeStatus = nextStatus
            await onStatusChange?(nextStatus)
        }
        return nextStatus
    }

    func purchase(status: SubscriptionStatus) async throws -> SubscriptionPurchaseOutcome {
        clearMessages()
        guard status != .free else { return .cancelled }

        if products.isEmpty {
            await loadProducts()
        }

        guard let product = product(for: status) else {
            throw SubscriptionManagerError.productsUnavailable
        }

        isPurchasing = true
        defer { isPurchasing = false }

        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            let transaction = try verifiedTransaction(from: verification)
            await transaction.finish()
            let latestStatus = await refreshEntitlements()
            infoMessage = L10n.Premium.purchaseSuccess.localized
            return .purchased(latestStatus)
        case .pending:
            infoMessage = L10n.Premium.purchasePending.localized
            return .pending
        case .userCancelled:
            return .cancelled
        @unknown default:
            throw SubscriptionManagerError.unknownPurchase
        }
    }

    func restorePurchases() async throws -> SubscriptionStatus {
        clearMessages()
        isRestoring = true
        defer { isRestoring = false }

        try await AppStore.sync()
        let status = await refreshEntitlements()
        infoMessage = status == .free
            ? L10n.Premium.restoreEmpty.localized
            : L10n.Premium.restoreSuccess.localized
        return status
    }

    func product(for status: SubscriptionStatus) -> Product? {
        guard let productID = status.productID else { return nil }
        return products.first(where: { $0.id == productID })
    }

    func priceText(for status: SubscriptionStatus) -> String {
        if let product = product(for: status) {
            return product.displayPrice
        }

        switch status {
        case .free:
            return ""
        case .premiumMonthly:
            return L10n.Premium.monthlyPrice.localized
        case .premiumYearly:
            return L10n.Premium.yearlyPrice.localized
        }
    }

    func isCurrentPlan(_ status: SubscriptionStatus) -> Bool {
        activeStatus == status && status != .free
    }

    func clearMessages() {
        errorMessage = nil
        infoMessage = nil
    }

    private func verifiedTransaction(from result: VerificationResult<Transaction>) throws -> Transaction {
        switch result {
        case .verified(let transaction):
            return transaction
        case .unverified:
            throw SubscriptionManagerError.verificationFailed
        }
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task { [weak self] in
            guard let self else { return }
            for await result in Transaction.updates {
                guard !Task.isCancelled else { return }
                if case .verified(let transaction) = result {
                    await transaction.finish()
                }
                _ = await self.refreshEntitlements()
            }
        }
    }
}
