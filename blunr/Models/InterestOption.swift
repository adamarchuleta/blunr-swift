import Foundation

enum InterestOption: String, CaseIterable, Codable, Identifiable {
    case men
    case women
    case everyone

    var id: String { rawValue }

    var titleKey: L10nKey {
        switch self {
        case .men:
            return L10n.Interest.men
        case .women:
            return L10n.Interest.women
        case .everyone:
            return L10n.Interest.everyone
        }
    }
}
