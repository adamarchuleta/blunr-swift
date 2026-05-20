import Foundation

enum GenderOption: String, CaseIterable, Codable, Identifiable {
    case man
    case woman
    case nonBinary

    var id: String { rawValue }

    var titleKey: L10nKey {
        switch self {
        case .man:
            return L10n.Gender.man
        case .woman:
            return L10n.Gender.woman
        case .nonBinary:
            return L10n.Gender.nonBinary
        }
    }
}
