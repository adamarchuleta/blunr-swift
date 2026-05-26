import Foundation
import GoogleSignIn

struct GoogleSignInSettings {
    let iOSClientID: String
    let serverClientID: String
    let reversedClientID: String

    static var isConfigured: Bool {
        (try? load()) != nil
    }

    static func load() throws -> GoogleSignInSettings {
        let iOSClientID = resolvedValue(
            environmentKey: "BLUNR_GOOGLE_IOS_CLIENT_ID",
            infoDictionaryKeys: ["GIDClientID", "BLUNR_GOOGLE_IOS_CLIENT_ID"]
        )
        let serverClientID = resolvedValue(
            environmentKey: "BLUNR_GOOGLE_SERVER_CLIENT_ID",
            infoDictionaryKeys: ["GIDServerClientID", "BLUNR_GOOGLE_SERVER_CLIENT_ID"]
        )
        let reversedClientID = resolvedValue(
            environmentKey: "BLUNR_GOOGLE_REVERSED_CLIENT_ID",
            infoDictionaryKeys: ["BLUNR_GOOGLE_REVERSED_CLIENT_ID", "REVERSED_CLIENT_ID"]
        )

        guard isValidGoogleClientID(iOSClientID) else {
            throw GoogleSignInConfigurationError.missingiOSClientID
        }
        guard isValidGoogleClientID(serverClientID) else {
            throw GoogleSignInConfigurationError.missingServerClientID
        }
        guard isValidReversedClientID(reversedClientID) else {
            throw GoogleSignInConfigurationError.missingReversedClientID
        }

        return GoogleSignInSettings(
            iOSClientID: iOSClientID,
            serverClientID: serverClientID,
            reversedClientID: reversedClientID
        )
    }

    @MainActor
    static func applyToSharedInstance() throws {
        let settings = try load()
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(
            clientID: settings.iOSClientID,
            serverClientID: settings.serverClientID
        )
    }

    private static func resolvedValue(environmentKey: String, infoDictionaryKeys: [String]) -> String {
        if let override = ProcessInfo.processInfo.environment[environmentKey] {
            let normalized = override.trimmingCharacters(in: .whitespacesAndNewlines)
            if !normalized.isEmpty {
                return normalized
            }
        }

        for key in infoDictionaryKeys {
            if let value = Bundle.main.object(forInfoDictionaryKey: key) as? String {
                let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
                if !normalized.isEmpty {
                    return normalized
                }
            }
        }

        return ""
    }

    private static func isValidGoogleClientID(_ value: String) -> Bool {
        let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return false }
        guard !isPlaceholder(normalized) else { return false }
        return normalized.contains(".apps.googleusercontent.com")
    }

    private static func isValidReversedClientID(_ value: String) -> Bool {
        let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return false }
        return !isPlaceholder(normalized)
    }

    private static func isPlaceholder(_ value: String) -> Bool {
        let uppercased = value.uppercased()
        return uppercased.contains("PLACEHOLDER") || value.contains("$(")
    }
}

enum GoogleSignInConfigurationError: LocalizedError {
    case missingiOSClientID
    case missingServerClientID
    case missingReversedClientID

    var errorDescription: String? {
        switch self {
        case .missingiOSClientID:
            return "Google Sign-In is not configured yet. Add the iOS client ID before continuing."
        case .missingServerClientID:
            return "Google Sign-In is not configured yet. Add the server client ID before continuing."
        case .missingReversedClientID:
            return "Google Sign-In is not configured yet. Add the reversed client ID URL scheme before continuing."
        }
    }
}
