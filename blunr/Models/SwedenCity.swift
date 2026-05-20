import Foundation

enum SwedenRegion: String, CaseIterable, Identifiable {
    case central
    case west
    case south
    case east
    case north

    var id: String { rawValue }

    var titleKey: L10nKey {
        switch self {
        case .central:
            return L10n.Location.regionCentral
        case .west:
            return L10n.Location.regionWest
        case .south:
            return L10n.Location.regionSouth
        case .east:
            return L10n.Location.regionEast
        case .north:
            return L10n.Location.regionNorth
        }
    }
}

enum SwedenCity: String, CaseIterable, Codable, Identifiable {
    case stockholm = "Stockholm"
    case goteborg = "Göteborg"
    case malmo = "Malmö"
    case uppsala = "Uppsala"
    case vasteras = "Västerås"
    case orebro = "Örebro"
    case linkoping = "Linköping"
    case helsingborg = "Helsingborg"
    case lund = "Lund"
    case umea = "Umeå"
    case jonkoping = "Jönköping"
    case norrkoping = "Norrköping"
    case gavle = "Gävle"
    case boras = "Borås"

    var id: String { rawValue }

    var displayName: String { rawValue }

    var region: SwedenRegion {
        switch self {
        case .stockholm, .uppsala, .vasteras, .orebro:
            return .central
        case .goteborg, .jonkoping, .boras:
            return .west
        case .malmo, .helsingborg, .lund:
            return .south
        case .linkoping, .norrkoping, .gavle:
            return .east
        case .umea:
            return .north
        }
    }

    static func cities(in region: SwedenRegion) -> [SwedenCity] {
        allCases.filter { $0.region == region }
    }

    static func canonical(from rawValue: String) -> SwedenCity? {
        let key = normalizedKey(for: rawValue)
        guard !key.isEmpty else { return nil }
        return aliases[key]
    }

    static func canonicalName(for rawValue: String) -> String {
        canonical(from: rawValue)?.displayName ?? rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static let aliases: [String: SwedenCity] = {
        var mapping = Dictionary(uniqueKeysWithValues: allCases.map { (normalizedKey(for: $0.displayName), $0) })
        mapping["gothenburg"] = .goteborg
        mapping["goeteborg"] = .goteborg
        return mapping
    }()

    private static func normalizedKey(for value: String) -> String {
        let folded = value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "sv_SE"))
            .lowercased()

        return folded.unicodeScalars
            .filter { CharacterSet.alphanumerics.contains($0) }
            .map(String.init)
            .joined()
    }
}
