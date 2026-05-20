import Foundation

enum SubscriptionStatus: String, Codable {
    case free
    case premiumMonthly
    case premiumYearly

    var productID: String? {
        switch self {
        case .free:
            return nil
        case .premiumMonthly:
            return PremiumConfiguration.monthlyProductID
        case .premiumYearly:
            return PremiumConfiguration.yearlyProductID
        }
    }

    var rank: Int {
        switch self {
        case .free:
            return 0
        case .premiumMonthly:
            return 1
        case .premiumYearly:
            return 2
        }
    }

    var labelKey: L10nKey {
        switch self {
        case .free:
            return L10n.statusFree
        case .premiumMonthly:
            return L10n.Premium.monthly
        case .premiumYearly:
            return L10n.Premium.yearly
        }
    }

    static func from(productID: String) -> SubscriptionStatus? {
        switch productID {
        case PremiumConfiguration.monthlyProductID:
            return .premiumMonthly
        case PremiumConfiguration.yearlyProductID:
            return .premiumYearly
        default:
            return nil
        }
    }

    static func bestActiveStatus(from statuses: some Sequence<SubscriptionStatus>) -> SubscriptionStatus {
        statuses.max(by: { $0.rank < $1.rank }) ?? .free
    }
}
