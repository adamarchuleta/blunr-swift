import Foundation

enum DiscoveryRadiusStore {
    private static let key = "blunr.discovery.radius"

    static func load() -> DiscoveryRadius {
        guard
            let rawValue = UserDefaults.standard.string(forKey: key),
            let radius = DiscoveryRadius(rawValue: rawValue)
        else {
            return .sameCity
        }
        return radius
    }

    static func save(_ radius: DiscoveryRadius) {
        UserDefaults.standard.set(radius.rawValue, forKey: key)
    }
}
