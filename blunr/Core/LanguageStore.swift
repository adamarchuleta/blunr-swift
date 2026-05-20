import Foundation

enum LanguageStore {
    private static let key = "blunr.language.current"

    static func load() -> AppLanguage {
        guard let rawValue = UserDefaults.standard.string(forKey: key),
              let language = AppLanguage(rawValue: rawValue)
        else {
            return .english
        }
        return language
    }

    static func save(_ language: AppLanguage) {
        UserDefaults.standard.set(language.rawValue, forKey: key)
    }
}
