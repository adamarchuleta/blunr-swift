import Foundation

enum ReportCategory: String, CaseIterable, Identifiable, Codable {
    case fakeProfile = "fake_profile"
    case harassment = "harassment"
    case inappropriateContent = "inappropriate_content"
    case spam = "spam"
    case underage = "underage"
    case other = "other"

    var id: String { rawValue }

    var titleKey: L10nKey {
        switch self {
        case .fakeProfile:
            return L10n.Moderation.fakeProfile
        case .harassment:
            return L10n.Moderation.harassment
        case .inappropriateContent:
            return L10n.Moderation.inappropriateContent
        case .spam:
            return L10n.Moderation.spam
        case .underage:
            return L10n.Moderation.underage
        case .other:
            return L10n.Moderation.other
        }
    }
}

protocol ModerationServicing {
    func blockUser(blockerUserID: String, blockedUserID: String) async throws
    func reportUser(
        reporterUserID: String,
        reportedUserID: String,
        category: ReportCategory,
        note: String?,
        matchID: String?,
        intentID: String?
    ) async throws
    func unmatch(matchID: String) async throws
}

struct NetworkModerationService: ModerationServicing {
    private let client = BackendClient()

    func blockUser(blockerUserID: String, blockedUserID: String) async throws {
        if LocalSessionMode.usesStandaloneLocalSession() {
            throw BackendError.server("Blocking requires the hosted service.")
        }

        struct BlockRequest: Encodable {
            let blockerUserID: String
            let blockedUserID: String
        }

        _ = try await client.request(
            "blocks",
            method: "POST",
            body: BlockRequest(blockerUserID: blockerUserID, blockedUserID: blockedUserID)
        ) as ModerationActionResponse
    }

    func reportUser(
        reporterUserID: String,
        reportedUserID: String,
        category: ReportCategory,
        note: String?,
        matchID: String?,
        intentID: String?
    ) async throws {
        if LocalSessionMode.usesStandaloneLocalSession() {
            throw BackendError.server("Reporting requires the hosted service.")
        }

        struct ReportRequest: Encodable {
            let reporterUserID: String
            let reportedUserID: String
            let category: String
            let note: String?
            let matchID: String?
            let intentID: String?
        }

        _ = try await client.request(
            "reports",
            method: "POST",
            body: ReportRequest(
                reporterUserID: reporterUserID,
                reportedUserID: reportedUserID,
                category: category.rawValue,
                note: note,
                matchID: matchID,
                intentID: intentID
            )
        ) as ModerationActionResponse
    }

    func unmatch(matchID: String) async throws {
        if LocalSessionMode.usesStandaloneLocalSession() {
            throw BackendError.server("Unmatching requires the hosted service.")
        }

        _ = try await client.requestWithoutBody(
            "matches/\(matchID)/unmatch",
            method: "POST"
        ) as ModerationActionResponse
    }
}

private struct ModerationActionResponse: Decodable {
    let ok: Bool
    let reportID: String?
}
