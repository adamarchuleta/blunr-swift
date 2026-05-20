import Foundation

protocol ReviewServicing {
    func approve(profileID: String) async throws -> UserProfile
}

struct NetworkReviewService: ReviewServicing {
    private let client = BackendClient()

    func approve(profileID: String) async throws -> UserProfile {
        if LocalSessionMode.currentUserID == profileID, var profile = LocalProfileStore.load(userID: profileID) {
            profile.reviewStatus = .approved
            LocalProfileStore.save(profile)
            return profile
        }
        return try await client.request("profiles/\(profileID)/review/approve", method: "POST", body: OptionalReviewRequest.none)
    }
}

private struct OptionalReviewRequest: Encodable {
    static let none = OptionalReviewRequest()
}
