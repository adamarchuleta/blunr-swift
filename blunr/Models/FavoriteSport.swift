import Foundation

enum FavoriteSport: String, CaseIterable, Codable, Identifiable {
    case football
    case tennis
    case padel
    case running
    case golf
    case skiing
    case hockey
    case basketball
    case gym
    case swimming

    var id: String { rawValue }

    var titleKey: L10nKey {
        L10nKey("sport.\(rawValue)")
    }
}
