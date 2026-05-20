import Foundation

struct IntentSignal: Identifiable, Codable {
    var id: String
    var fromUserID: String
    var toUserID: String
    var createdAt: String
    var status: IntentStatus
    var message: String?
    var senderProfile: UserProfile?
    var recipientProfile: UserProfile?
}

enum IntentDecisionAction {
    case accept
    case pass
    case shortlist

    var endpoint: String {
        switch self {
        case .accept:
            return "accept"
        case .pass:
            return "pass"
        case .shortlist:
            return "shortlist"
        }
    }
}
