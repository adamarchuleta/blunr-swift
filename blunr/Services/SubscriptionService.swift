import Foundation

protocol SubscriptionServicing {
    func currentStatus() -> SubscriptionStatus
    func updating(status: SubscriptionStatus, for profile: UserProfile) async throws -> UserProfile
}

struct NetworkSubscriptionService: SubscriptionServicing {
    private let profileService = NetworkProfileService()

    func currentStatus() -> SubscriptionStatus {
        if let userID = LocalSessionMode.currentUserID,
           let profile = LocalProfileStore.load(userID: userID) {
            return profile.subscriptionStatus
        }
        return .free
    }

    func updating(status: SubscriptionStatus, for profile: UserProfile) async throws -> UserProfile {
        try await profileService.updateSubscription(status, for: profile)
    }
}
