import Foundation

enum ChatMediaKind: String, Codable {
    case image
    case video
}

struct ChatMessage: Identifiable, Codable, Equatable {
    var id: String
    var matchID: String
    var senderID: String
    var body: String
    var mediaURL: String?
    var mediaContentType: String?
    var mediaKind: ChatMediaKind?
    var createdAt: String

    func isFrom(userID: String) -> Bool {
        senderID == userID
    }

    var hasMedia: Bool {
        mediaURL != nil && mediaKind != nil
    }
}
