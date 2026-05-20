import Foundation

enum EducationLevel: String, CaseIterable, Codable, Identifiable {
    case unspecified
    case highSchool
    case vocational
    case bachelor
    case master
    case phd

    var id: String { rawValue }

    var titleKey: L10nKey {
        switch self {
        case .unspecified:
            return "education.unspecified"
        case .highSchool:
            return "education.highschool"
        case .vocational:
            return "education.vocational"
        case .bachelor:
            return "education.bachelor"
        case .master:
            return "education.master"
        case .phd:
            return "education.phd"
        }
    }
}
