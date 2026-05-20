import SwiftUI

struct L10nKey: ExpressibleByStringLiteral, Hashable, Sendable {
    let rawValue: String

    init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    init(stringLiteral value: StringLiteralType) {
        self.rawValue = value
    }

    var localized: String {
        LocalizationBundle.localizedString(forKey: rawValue)
    }
}

extension Text {
    init(_ key: L10nKey) {
        self.init(verbatim: key.localized)
    }
}
