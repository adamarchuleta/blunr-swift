import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case english
    case swedish

    var id: String { rawValue }

    var localeIdentifier: String {
        switch self {
        case .english:
            return "en"
        case .swedish:
            return "sv"
        }
    }

    var titleKey: L10nKey {
        switch self {
        case .english:
            return L10n.Settings.languageEnglish
        case .swedish:
            return L10n.Settings.languageSwedish
        }
    }
}
