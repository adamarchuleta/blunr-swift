import Foundation

enum MatchStatus: String, Codable {
    case active
    case unmatched
    case blocked
}

struct MatchRecord: Identifiable, Codable {
    var id: String
    var userA: String
    var userB: String
    var originIntentID: String
    var createdAt: String
    var status: MatchStatus = .active
    var otherProfile: UserProfile?
    var lastMessageBody: String? = nil
    var lastMessageMediaKind: ChatMediaKind? = nil
    var lastMessageAt: String? = nil
    var messageCount: Int = 0

    init(
        id: String,
        userA: String,
        userB: String,
        originIntentID: String,
        createdAt: String,
        status: MatchStatus = .active,
        otherProfile: UserProfile? = nil,
        lastMessageBody: String? = nil,
        lastMessageMediaKind: ChatMediaKind? = nil,
        lastMessageAt: String? = nil,
        messageCount: Int = 0
    ) {
        self.id = id
        self.userA = userA
        self.userB = userB
        self.originIntentID = originIntentID
        self.createdAt = createdAt
        self.status = status
        self.otherProfile = otherProfile
        self.lastMessageBody = lastMessageBody
        self.lastMessageMediaKind = lastMessageMediaKind
        self.lastMessageAt = lastMessageAt
        self.messageCount = messageCount
    }

    enum CodingKeys: String, CodingKey {
        case id
        case userA
        case userB
        case originIntentID
        case createdAt
        case status
        case otherProfile
        case lastMessageBody
        case lastMessageMediaKind
        case lastMessageAt
        case messageCount
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        userA = try container.decode(String.self, forKey: .userA)
        userB = try container.decode(String.self, forKey: .userB)
        originIntentID = try container.decode(String.self, forKey: .originIntentID)
        createdAt = try container.decode(String.self, forKey: .createdAt)
        status = try container.decodeIfPresent(MatchStatus.self, forKey: .status) ?? .active
        otherProfile = try container.decodeIfPresent(UserProfile.self, forKey: .otherProfile)
        lastMessageBody = try container.decodeIfPresent(String.self, forKey: .lastMessageBody)
        lastMessageMediaKind = try container.decodeIfPresent(ChatMediaKind.self, forKey: .lastMessageMediaKind)
        lastMessageAt = try container.decodeIfPresent(String.self, forKey: .lastMessageAt)
        messageCount = try container.decodeIfPresent(Int.self, forKey: .messageCount) ?? 0
    }
}
