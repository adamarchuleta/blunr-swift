import Foundation

struct OnboardingDraftSnapshot: Codable {
    var currentStep: Int
    var answers: OnboardingAnswer
    var showCompletion: Bool
}

enum OnboardingDraftStore {
    private static let key = "blunr.onboarding.draft"

    static func load() -> OnboardingDraftSnapshot? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(OnboardingDraftSnapshot.self, from: data)
    }

    static func save(_ snapshot: OnboardingDraftSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}
