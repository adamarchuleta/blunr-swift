import Foundation

enum BackendConfig {
    private static let fallbackBaseURL = "https://blunr-backend.onrender.com"

    static let baseURL: URL = {
        if let override = ProcessInfo.processInfo.environment["BLUNR_API_BASE_URL"],
           let url = URL(string: override),
           !override.isEmpty {
            return url
        }

        if let override = Bundle.main.object(forInfoDictionaryKey: "BLUNR_API_BASE_URL") as? String,
           let url = URL(string: override),
           !override.isEmpty {
            return url
        }

        return URL(string: fallbackBaseURL)!
    }()
}
