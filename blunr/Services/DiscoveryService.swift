import Foundation

protocol DiscoveryServicing {
    func fetchDiscovery(viewerID: String, radius: DiscoveryRadius) async throws -> [UserProfile]
    func fetchExplore(viewerID: String, radius: DiscoveryRadius) async throws -> [ExploreSection]
    func passProfile(viewerID: String, candidateID: String) async throws
}

struct NetworkDiscoveryService: DiscoveryServicing {
    private let client = BackendClient()

    func fetchDiscovery(viewerID: String, radius: DiscoveryRadius) async throws -> [UserProfile] {
        if LocalSessionMode.currentUserID == viewerID {
            return []
        }
        do {
            return try await client.requestWithoutBody(
                "discovery",
                queryItems: [
                    URLQueryItem(name: "viewerId", value: viewerID),
                    URLQueryItem(name: "radius", value: radius.rawValue)
                ]
            )
        } catch {
            if await SupabaseProfileStore.currentAuthenticatedUserID() == viewerID {
                return []
            }
            throw error
        }
    }

    func fetchExplore(viewerID: String, radius: DiscoveryRadius) async throws -> [ExploreSection] {
        if LocalSessionMode.currentUserID == viewerID {
            return []
        }
        do {
            return try await client.requestWithoutBody(
                "explore",
                queryItems: [
                    URLQueryItem(name: "viewerId", value: viewerID),
                    URLQueryItem(name: "radius", value: radius.rawValue)
                ]
            )
        } catch {
            if await SupabaseProfileStore.currentAuthenticatedUserID() == viewerID {
                return []
            }
            throw error
        }
    }

    func passProfile(viewerID: String, candidateID: String) async throws {
        if LocalSessionMode.currentUserID == viewerID {
            return
        }

        _ = try await client.request(
            "discovery/pass",
            method: "POST",
            body: DiscoveryPassPayload(viewerID: viewerID, candidateID: candidateID)
        ) as DiscoveryPassResponse
    }
}

private struct DiscoveryPassPayload: Encodable {
    let viewerID: String
    let candidateID: String
}

private struct DiscoveryPassResponse: Decodable {
    let ok: Bool
}
