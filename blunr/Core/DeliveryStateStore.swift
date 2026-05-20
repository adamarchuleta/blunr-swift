import Foundation

struct DeliveryNotice: Identifiable, Equatable {
    let id = UUID()
    let message: String
    let systemImage: String
}

struct DeliveryStateSnapshot: Codable {
    var hasInitialized = false
    var lastSeenInboxAt: String?
    var seenMatchActivityByID: [String: String] = [:]
}

enum DeliveryStateStore {
    private static let defaults = UserDefaults.standard
    private static let keyPrefix = "blunr.delivery.state."

    static func load(userID: String) -> DeliveryStateSnapshot {
        guard !userID.isEmpty else { return DeliveryStateSnapshot() }
        guard let data = defaults.data(forKey: key(for: userID)) else {
            return DeliveryStateSnapshot()
        }

        do {
            return try JSONDecoder().decode(DeliveryStateSnapshot.self, from: data)
        } catch {
            return DeliveryStateSnapshot()
        }
    }

    static func save(_ snapshot: DeliveryStateSnapshot, userID: String) {
        guard !userID.isEmpty else { return }
        do {
            let data = try JSONEncoder().encode(snapshot)
            defaults.set(data, forKey: key(for: userID))
        } catch {
            defaults.removeObject(forKey: key(for: userID))
        }
    }

    private static func key(for userID: String) -> String {
        "\(keyPrefix)\(userID)"
    }
}
