import Foundation

enum MusicGenre: String, CaseIterable, Codable, Identifiable {
    case unspecified
    case pop
    case hipHop
    case rnb
    case indie
    case electronic
    case house
    case rock
    case jazz
    case classical
    case afrobeat

    var id: String { rawValue }

    var titleKey: L10nKey {
        switch self {
        case .unspecified:
            return "music.unspecified"
        default:
            return L10nKey("music.\(rawValue)")
        }
    }
}
