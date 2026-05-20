import Foundation

protocol MatchServicing {
    func fetchMatches(userID: String) async throws -> [MatchRecord]
}

struct NetworkMatchService: MatchServicing {
    private let client = BackendClient()

    func fetchMatches(userID: String) async throws -> [MatchRecord] {
        if LocalSessionMode.currentUserID == userID {
            return []
        }
        do {
            return try await client.requestWithoutBody(
                "matches",
                queryItems: [URLQueryItem(name: "userId", value: userID)]
            )
        } catch {
            if await SupabaseProfileStore.currentAuthenticatedUserID() == userID {
                return []
            }
            throw error
        }
    }
}
