import Foundation

protocol ChatServicing {
    func fetchMessages(matchID: String) async throws -> [ChatMessage]
    func sendMessage(matchID: String, body: String) async throws -> ChatMessage
}

struct NetworkChatService: ChatServicing {
    private let client = BackendClient()

    func fetchMessages(matchID: String) async throws -> [ChatMessage] {
        try await client.requestWithoutBody("matches/\(matchID)/messages")
    }

    func sendMessage(matchID: String, body: String) async throws -> ChatMessage {
        struct MessageRequest: Encodable {
            let body: String
        }

        return try await client.request(
            "matches/\(matchID)/messages",
            method: "POST",
            body: MessageRequest(body: body)
        )
    }
}
