import Foundation

protocol IntentServicing {
    func fetchInbox(userID: String) async throws -> [IntentSignal]
    func sendIntent(from fromUserID: String, to toUserID: String, message: String?) async throws -> IntentSignal
    func respond(intentID: String, action: IntentDecisionAction) async throws -> IntentSignal
}

struct NetworkIntentService: IntentServicing {
    private let client = BackendClient()

    func fetchInbox(userID: String) async throws -> [IntentSignal] {
        if LocalSessionMode.currentUserID == userID {
            return []
        }
        do {
            return try await client.requestWithoutBody(
                "inbox",
                queryItems: [URLQueryItem(name: "userId", value: userID)]
            )
        } catch {
            if await SupabaseProfileStore.currentAuthenticatedUserID() == userID {
                return []
            }
            throw error
        }
    }

    func sendIntent(from fromUserID: String, to toUserID: String, message: String?) async throws -> IntentSignal {
        if LocalSessionMode.currentUserID == fromUserID {
            throw BackendError.server("Introductions require the hosted service.")
        }

        struct IntentRequest: Encodable {
            let fromUserID: String
            let toUserID: String
            let message: String?
        }

        return try await client.request(
            "intents",
            method: "POST",
            body: IntentRequest(fromUserID: fromUserID, toUserID: toUserID, message: message)
        )
    }

    func respond(intentID: String, action: IntentDecisionAction) async throws -> IntentSignal {
        if LocalSessionMode.usesStandaloneLocalSession() {
            throw BackendError.server("Introductions require the hosted service.")
        }
        return try await client.request("intents/\(intentID)/\(action.endpoint)", method: "POST", body: EmptyIntentBody.none)
    }
}

private struct EmptyIntentBody: Encodable {
    static let none = EmptyIntentBody()
}
