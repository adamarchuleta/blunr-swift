import Foundation

struct ChatMessage: Identifiable, Codable, Equatable {
    var id: String
    var matchID: String
    var senderID: String
    var body: String
    var createdAt: String

    func isFrom(userID: String) -> Bool {
        senderID == userID
    }
}
