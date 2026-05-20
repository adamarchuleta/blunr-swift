import Foundation

enum LocalSessionMode {
    static let guestUserID = "guest.local.blunr"

    static func usesStandaloneLocalSession(_ session: UserSession? = SessionStore.load()) -> Bool {
        guard let session else { return false }
        let isStandaloneMethod = session.method == AuthMethod.apple.rawValue || session.method == AuthMethod.guest.rawValue
        return isStandaloneMethod && (session.token?.isEmpty ?? true)
    }

    static var currentUserID: String? {
        guard let session = SessionStore.load(), usesStandaloneLocalSession(session) else { return nil }
        return session.userID
    }
}

enum LocalProfileStore {
    private static let keyPrefix = "blunr.profile."

    static func load(userID: String) -> UserProfile? {
        guard let data = UserDefaults.standard.data(forKey: key(for: userID)) else { return nil }
        return try? JSONDecoder().decode(UserProfile.self, from: data)
    }

    static func save(_ profile: UserProfile) {
        guard let data = try? JSONEncoder().encode(profile) else { return }
        UserDefaults.standard.set(data, forKey: key(for: profile.id))
    }

    static func delete(userID: String) {
        UserDefaults.standard.removeObject(forKey: key(for: userID))
    }

    private static func key(for userID: String) -> String {
        keyPrefix + userID
    }
}
