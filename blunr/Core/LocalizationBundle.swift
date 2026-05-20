import Foundation

enum LocalizationBundle {
    private static var activeBundle: Bundle = Bundle.main

    static func apply(language: AppLanguage) {
        guard let path = Bundle.main.path(forResource: language.localeIdentifier, ofType: "lproj"),
              let languageBundle = Bundle(path: path)
        else {
            activeBundle = Bundle.main
            return
        }

        activeBundle = languageBundle
    }

    static func localizedString(forKey key: String) -> String {
        activeBundle.localizedString(forKey: key, value: nil, table: nil)
    }
}
