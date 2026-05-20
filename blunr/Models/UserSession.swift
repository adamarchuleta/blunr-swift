import Foundation

struct UserSession: Codable, Equatable {
    var userID: String
    var method: String
    var identifier: String
    var token: String?
}

struct SessionEnvelope: Codable {
    var session: UserSession
    var profile: UserProfile
}
