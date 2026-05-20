import Foundation

enum ProfileReviewStatus: String, Codable {
    case notStarted
    case instagramRequired
    case onboardingIncomplete
    case submitted
    case underReview
    case approved
    case rejected

    var titleKey: L10nKey {
        switch self {
        case .notStarted:
            return L10n.Status.notStarted
        case .instagramRequired:
            return L10n.Status.instagramRequired
        case .onboardingIncomplete:
            return L10n.Status.onboardingIncomplete
        case .submitted:
            return L10n.Status.submitted
        case .underReview:
            return L10n.Status.underReview
        case .approved:
            return L10n.Status.approved
        case .rejected:
            return L10n.Status.rejected
        }
    }
}
