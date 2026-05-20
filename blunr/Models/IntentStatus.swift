import Foundation

enum IntentStatus: String, Codable {
    case submitted
    case seen
    case shortlisted
    case accepted
    case passed
    case expired

    var titleKey: L10nKey {
        switch self {
        case .submitted:
            return L10n.Intent.statusSubmitted
        case .seen:
            return L10n.Intent.statusSeen
        case .shortlisted:
            return L10n.Intent.statusShortlisted
        case .accepted:
            return L10n.Intent.statusAccepted
        case .passed:
            return L10n.Intent.statusPassed
        case .expired:
            return L10n.Intent.statusExpired
        }
    }
}
