import Foundation

enum ProfileInterest: String, CaseIterable, Codable, Identifiable {
    case hiking
    case playingSports
    case gym
    case running
    case yoga
    case travel
    case cityBreaks
    case cooking
    case dinnerDates
    case coffee
    case wine
    case liveMusic
    case concerts
    case photography
    case art
    case design
    case fashion
    case films
    case books
    case weekendTrips

    var id: String { rawValue }

    var titleKey: L10nKey {
        L10nKey("interest.\(rawValue)")
    }
}
