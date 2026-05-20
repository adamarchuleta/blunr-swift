import Foundation

struct UserProfile: Identifiable, Codable {
    var id: String = UUID().uuidString
    var displayName: String
    var age: Int
    var gender: GenderOption
    var interestedIn: InterestOption
    var location: String
    var interests: [ProfileInterest]
    var favoriteSports: [FavoriteSport]
    var favoriteMusicGenre: MusicGenre
    var favoriteArtist: String
    var favoriteBand: String
    var heightCM: Int?
    var educationLevel: EducationLevel
    var jobTitle: String
    var bio: String
    var instagramHandle: String
    var photoItems: [PhotoItem]
    var isVisible: Bool
    var accountStatus: AccountStatus
    var accountStatusNote: String? = nil
    var reviewStatus: ProfileReviewStatus
    var subscriptionStatus: SubscriptionStatus
    var createdAt: String? = nil
    var lastActiveAt: String? = nil
    var reviewNote: String? = nil
    var reviewUpdatedAt: String? = nil

    init(
        id: String = UUID().uuidString,
        displayName: String,
        age: Int,
        gender: GenderOption,
        interestedIn: InterestOption,
        location: String,
        interests: [ProfileInterest] = [],
        favoriteSports: [FavoriteSport] = [],
        favoriteMusicGenre: MusicGenre = .unspecified,
        favoriteArtist: String = "",
        favoriteBand: String = "",
        heightCM: Int? = nil,
        educationLevel: EducationLevel = .unspecified,
        jobTitle: String = "",
        bio: String,
        instagramHandle: String,
        photoItems: [PhotoItem],
        isVisible: Bool,
        accountStatus: AccountStatus = .active,
        accountStatusNote: String? = nil,
        reviewStatus: ProfileReviewStatus,
        subscriptionStatus: SubscriptionStatus,
        createdAt: String? = nil,
        lastActiveAt: String? = nil,
        reviewNote: String? = nil,
        reviewUpdatedAt: String? = nil
    ) {
        self.id = id
        self.displayName = displayName
        self.age = age
        self.gender = gender
        self.interestedIn = interestedIn
        self.location = location
        self.interests = interests
        self.favoriteSports = favoriteSports
        self.favoriteMusicGenre = favoriteMusicGenre
        self.favoriteArtist = favoriteArtist
        self.favoriteBand = favoriteBand
        self.heightCM = heightCM
        self.educationLevel = educationLevel
        self.jobTitle = jobTitle
        self.bio = bio
        self.instagramHandle = instagramHandle
        self.photoItems = photoItems
        self.isVisible = isVisible
        self.accountStatus = accountStatus
        self.accountStatusNote = accountStatusNote
        self.reviewStatus = reviewStatus
        self.subscriptionStatus = subscriptionStatus
        self.createdAt = createdAt
        self.lastActiveAt = lastActiveAt
        self.reviewNote = reviewNote
        self.reviewUpdatedAt = reviewUpdatedAt
    }

    var firstNameOrFallback: String {
        displayName.isEmpty ? "Blunr Member" : displayName
    }

    var firstPhoto: PhotoItem? {
        photoItems.first
    }

    var city: SwedenCity? {
        SwedenCity.canonical(from: location)
    }

    var displayLocation: String {
        city?.displayName ?? location
    }

    var localizedInterestTitles: [String] {
        interests.map { $0.titleKey.localized }
    }

    var localizedFavoriteSportTitles: [String] {
        favoriteSports.map { $0.titleKey.localized }
    }

    var trimmedFavoriteArtist: String {
        favoriteArtist.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedFavoriteBand: String {
        favoriteBand.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedJobTitle: String {
        jobTitle.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var displayHeight: String? {
        guard let heightCM else { return nil }
        return "\(heightCM) cm"
    }

    var createdAtDate: Date? {
        guard let createdAt else { return nil }
        return Self.timestampFormatterWithFractionalSeconds.date(from: createdAt)
            ?? Self.timestampFormatter.date(from: createdAt)
    }

    var reviewUpdatedAtDate: Date? {
        guard let reviewUpdatedAt else { return nil }
        return Self.timestampFormatterWithFractionalSeconds.date(from: reviewUpdatedAt)
            ?? Self.timestampFormatter.date(from: reviewUpdatedAt)
    }

    var isFreshDiscoveryCandidate: Bool {
        guard let createdAtDate else { return false }
        guard let recentThreshold = Calendar.current.date(byAdding: .day, value: -14, to: Date()) else {
            return false
        }
        return createdAtDate >= recentThreshold
    }

    private static let timestampFormatterWithFractionalSeconds: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let timestampFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    enum CodingKeys: String, CodingKey {
        case id
        case displayName
        case age
        case gender
        case interestedIn
        case location
        case interests
        case favoriteSports
        case favoriteMusicGenre
        case favoriteArtist
        case favoriteBand
        case heightCM
        case educationLevel
        case jobTitle
        case bio
        case instagramHandle
        case photoItems
        case isVisible
        case accountStatus
        case accountStatusNote
        case reviewStatus
        case subscriptionStatus
        case createdAt
        case lastActiveAt
        case reviewNote
        case reviewUpdatedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        displayName = try container.decodeIfPresent(String.self, forKey: .displayName) ?? ""
        age = try container.decodeIfPresent(Int.self, forKey: .age) ?? 0
        gender = try container.decodeIfPresent(GenderOption.self, forKey: .gender) ?? .woman
        interestedIn = try container.decodeIfPresent(InterestOption.self, forKey: .interestedIn) ?? .men
        location = try container.decodeIfPresent(String.self, forKey: .location) ?? ""
        interests = try container.decodeIfPresent([ProfileInterest].self, forKey: .interests) ?? []
        favoriteSports = try container.decodeIfPresent([FavoriteSport].self, forKey: .favoriteSports) ?? []
        favoriteMusicGenre = try container.decodeIfPresent(MusicGenre.self, forKey: .favoriteMusicGenre) ?? .unspecified
        favoriteArtist = try container.decodeIfPresent(String.self, forKey: .favoriteArtist) ?? ""
        favoriteBand = try container.decodeIfPresent(String.self, forKey: .favoriteBand) ?? ""
        heightCM = try container.decodeIfPresent(Int.self, forKey: .heightCM)
        educationLevel = try container.decodeIfPresent(EducationLevel.self, forKey: .educationLevel) ?? .unspecified
        jobTitle = try container.decodeIfPresent(String.self, forKey: .jobTitle) ?? ""
        bio = try container.decodeIfPresent(String.self, forKey: .bio) ?? ""
        instagramHandle = try container.decodeIfPresent(String.self, forKey: .instagramHandle) ?? ""
        photoItems = try container.decodeIfPresent([PhotoItem].self, forKey: .photoItems) ?? []
        isVisible = try container.decodeIfPresent(Bool.self, forKey: .isVisible) ?? true
        accountStatus = try container.decodeIfPresent(AccountStatus.self, forKey: .accountStatus) ?? .active
        accountStatusNote = try container.decodeIfPresent(String.self, forKey: .accountStatusNote)
        reviewStatus = try container.decodeIfPresent(ProfileReviewStatus.self, forKey: .reviewStatus) ?? .notStarted
        subscriptionStatus = try container.decodeIfPresent(SubscriptionStatus.self, forKey: .subscriptionStatus) ?? .free
        createdAt = try container.decodeIfPresent(String.self, forKey: .createdAt)
        lastActiveAt = try container.decodeIfPresent(String.self, forKey: .lastActiveAt)
        reviewNote = try container.decodeIfPresent(String.self, forKey: .reviewNote)
        reviewUpdatedAt = try container.decodeIfPresent(String.self, forKey: .reviewUpdatedAt)
    }
}
