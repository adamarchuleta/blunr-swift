import Foundation

enum DiscoveryRadius: String, CaseIterable, Codable, Identifiable {
    case sameCity
    case nearbyCities
    case anywhereInSweden

    var id: String { rawValue }

    var titleKey: L10nKey {
        switch self {
        case .sameCity:
            return L10n.Discover.radiusSameCity
        case .nearbyCities:
            return L10n.Discover.radiusNearby
        case .anywhereInSweden:
            return L10n.Discover.radiusAnywhere
        }
    }
}
