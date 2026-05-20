import Foundation

enum ExploreSectionKind: String, Codable, CaseIterable, Identifiable {
    case sports
    case degree
    case music
    case travel
    case creative
    case social

    var id: String { rawValue }

    var titleKey: L10nKey {
        switch self {
        case .sports:
            return L10n.Explore.sectionSportsTitle
        case .degree:
            return L10n.Explore.sectionDegreeTitle
        case .music:
            return L10n.Explore.sectionMusicTitle
        case .travel:
            return L10n.Explore.sectionTravelTitle
        case .creative:
            return L10n.Explore.sectionCreativeTitle
        case .social:
            return L10n.Explore.sectionSocialTitle
        }
    }

    var subtitleKey: L10nKey {
        switch self {
        case .sports:
            return L10n.Explore.sectionSportsBody
        case .degree:
            return L10n.Explore.sectionDegreeBody
        case .music:
            return L10n.Explore.sectionMusicBody
        case .travel:
            return L10n.Explore.sectionTravelBody
        case .creative:
            return L10n.Explore.sectionCreativeBody
        case .social:
            return L10n.Explore.sectionSocialBody
        }
    }
}

struct ExploreSection: Identifiable, Decodable {
    let id: ExploreSectionKind
    let profiles: [UserProfile]

    enum CodingKeys: String, CodingKey {
        case id
        case profiles
    }

    init(id: ExploreSectionKind, profiles: [UserProfile]) {
        self.id = id
        self.profiles = profiles
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(ExploreSectionKind.self, forKey: .id)
        profiles = try container.decode([UserProfile].self, forKey: .profiles)
    }
}
