import Foundation
import Supabase

enum SupabaseProfileStore {
    private static let profileColumns = "id,display_name,age,gender,interested_in,location,interests,favorite_sports,favorite_music_genre,favorite_artist,favorite_band,height_cm,education_level,job_title,bio,instagram_handle,is_visible,account_status,account_status_note,review_status,subscription_status,created_at,last_active_at"
    private static let photoColumns = "id,image_data,storage_path,content_type,placeholder_index,sort_order"

    static func currentAuthenticatedUserID() async -> String? {
        await SupabaseService.sessionIfAvailable()?.user.id.uuidString
    }

    static func ensureCurrentProfile() async throws -> UserProfile {
        guard let session = await SupabaseService.sessionIfAvailable() else {
            throw BackendError.server("No active Supabase session is available.")
        }

        let userID = session.user.id.uuidString

        if let existing = try await fetchProfile(userID: userID) {
            LocalProfileStore.save(existing)
            return existing
        }

        let bootstrap = ProfileRow(
            id: userID,
            displayName: derivedDisplayName(from: session.user) ?? "",
            age: 0,
            gender: .woman,
            interestedIn: .men,
            location: "",
            interests: [],
            favoriteSports: [],
            favoriteMusicGenre: .unspecified,
            favoriteArtist: "",
            favoriteBand: "",
            heightCM: nil,
            educationLevel: .unspecified,
            jobTitle: "",
            bio: "",
            instagramHandle: "",
            isVisible: true,
            accountStatus: .active,
            accountStatusNote: nil,
            reviewStatus: .notStarted,
            subscriptionStatus: .free,
            createdAt: nil,
            lastActiveAt: nil
        )

        try await SupabaseService.client
            .from("profiles")
            .insert(bootstrap)
            .execute()

        let created = try await fetchProfile(userID: userID) ?? bootstrap.makeProfile(photoItems: [])
        LocalProfileStore.save(created)
        return created
    }

    static func updateCurrentProfile(
        profileID: String,
        displayName: String? = nil,
        age: Int? = nil,
        gender: GenderOption? = nil,
        interestedIn: InterestOption? = nil,
        location: String? = nil,
        interests: [ProfileInterest]? = nil,
        favoriteSports: [FavoriteSport]? = nil,
        favoriteMusicGenre: MusicGenre? = nil,
        favoriteArtist: String? = nil,
        favoriteBand: String? = nil,
        heightCM: Int? = nil,
        educationLevel: EducationLevel? = nil,
        jobTitle: String? = nil,
        bio: String? = nil,
        instagramHandle: String? = nil,
        isVisible: Bool? = nil,
        reviewStatus: ProfileReviewStatus? = nil,
        subscriptionStatus: SubscriptionStatus? = nil,
        photoItems: [PhotoItem]? = nil
    ) async throws -> UserProfile {
        try await requireCurrentUser(profileID: profileID)

        let update = ProfileUpdateRow(
            displayName: displayName,
            age: age,
            gender: gender,
            interestedIn: interestedIn,
            location: location,
            interests: interests,
            favoriteSports: favoriteSports,
            favoriteMusicGenre: favoriteMusicGenre,
            favoriteArtist: favoriteArtist,
            favoriteBand: favoriteBand,
            heightCM: heightCM,
            educationLevel: educationLevel,
            jobTitle: jobTitle,
            bio: bio,
            instagramHandle: instagramHandle,
            isVisible: isVisible,
            reviewStatus: reviewStatus,
            subscriptionStatus: subscriptionStatus
        )

        if update.hasValues {
            try await SupabaseService.client
                .from("profiles")
                .update(update)
                .eq("id", value: profileID)
                .execute()
        }

        if let photoItems {
            try await replacePhotoItems(profileID: profileID, photoItems: photoItems)
        }

        let refreshed = try await ensureCurrentProfile()
        LocalProfileStore.save(refreshed)
        return refreshed
    }

    private static func fetchProfile(userID: String) async throws -> UserProfile? {
        let rows: [ProfileRow] = try await SupabaseService.client
            .from("profiles")
            .select(profileColumns)
            .eq("id", value: userID)
            .execute()
            .value

        guard let row = rows.first else { return nil }

        let photos: [PhotoRow] = try await SupabaseService.client
            .from("photo_items")
            .select(photoColumns)
            .eq("profile_id", value: userID)
            .order("sort_order")
            .order("placeholder_index")
            .execute()
            .value

        return row.makeProfile(photoItems: photos.map(\.photoItem))
    }

    private static func replacePhotoItems(profileID: String, photoItems: [PhotoItem]) async throws {
        try await SupabaseService.client
            .from("photo_items")
            .delete()
            .eq("profile_id", value: profileID)
            .execute()

        guard !photoItems.isEmpty else { return }

        let rows = photoItems.enumerated().map { offset, item in
            PhotoRow(
                id: item.id,
                profileID: profileID,
                imageData: item.imageData?.base64EncodedString(),
                storagePath: item.storagePath,
                contentType: item.contentType,
                placeholderIndex: item.placeholderIndex,
                sortOrder: offset
            )
        }

        try await SupabaseService.client
            .from("photo_items")
            .insert(rows)
            .execute()
    }

    private static func requireCurrentUser(profileID: String) async throws {
        guard let currentUserID = await currentAuthenticatedUserID(), currentUserID == profileID else {
            throw BackendError.server("The signed-in account does not match this profile.")
        }
    }

    private static func derivedDisplayName(from user: User) -> String? {
        if let fullName = user.userMetadata["full_name"]?.stringValue?.trimmingCharacters(in: .whitespacesAndNewlines),
           !fullName.isEmpty {
            return fullName
        }

        if let givenName = user.userMetadata["given_name"]?.stringValue?.trimmingCharacters(in: .whitespacesAndNewlines),
           !givenName.isEmpty {
            return givenName
        }

        guard let email = user.email else { return nil }
        let localPart = email.split(separator: "@").first.map(String.init) ?? ""
        let cleaned = localPart.replacingOccurrences(of: ".", with: " ").trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? nil : cleaned.capitalized
    }
}

private struct ProfileRow: Codable {
    let id: String
    let displayName: String
    let age: Int
    let gender: GenderOption
    let interestedIn: InterestOption
    let location: String
    let interests: [ProfileInterest]
    let favoriteSports: [FavoriteSport]
    let favoriteMusicGenre: MusicGenre
    let favoriteArtist: String
    let favoriteBand: String
    let heightCM: Int?
    let educationLevel: EducationLevel
    let jobTitle: String
    let bio: String
    let instagramHandle: String
    let isVisible: Bool
    let accountStatus: AccountStatus
    let accountStatusNote: String?
    let reviewStatus: ProfileReviewStatus
    let subscriptionStatus: SubscriptionStatus
    let createdAt: String?
    let lastActiveAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case displayName = "display_name"
        case age
        case gender
        case interestedIn = "interested_in"
        case location
        case interests
        case favoriteSports = "favorite_sports"
        case favoriteMusicGenre = "favorite_music_genre"
        case favoriteArtist = "favorite_artist"
        case favoriteBand = "favorite_band"
        case heightCM = "height_cm"
        case educationLevel = "education_level"
        case jobTitle = "job_title"
        case bio
        case instagramHandle = "instagram_handle"
        case isVisible = "is_visible"
        case accountStatus = "account_status"
        case accountStatusNote = "account_status_note"
        case reviewStatus = "review_status"
        case subscriptionStatus = "subscription_status"
        case createdAt = "created_at"
        case lastActiveAt = "last_active_at"
    }

    func makeProfile(photoItems: [PhotoItem]) -> UserProfile {
        UserProfile(
            id: id,
            displayName: displayName,
            age: age,
            gender: gender,
            interestedIn: interestedIn,
            location: SwedenCity.canonicalName(for: location),
            interests: interests,
            favoriteSports: favoriteSports,
            favoriteMusicGenre: favoriteMusicGenre,
            favoriteArtist: favoriteArtist,
            favoriteBand: favoriteBand,
            heightCM: heightCM,
            educationLevel: educationLevel,
            jobTitle: jobTitle,
            bio: bio,
            instagramHandle: instagramHandle,
            photoItems: photoItems,
            isVisible: isVisible,
            accountStatus: accountStatus,
            accountStatusNote: accountStatusNote,
            reviewStatus: reviewStatus,
            subscriptionStatus: subscriptionStatus,
            createdAt: createdAt,
            lastActiveAt: lastActiveAt
        )
    }
}

private struct ProfileUpdateRow: Encodable {
    let displayName: String?
    let age: Int?
    let gender: GenderOption?
    let interestedIn: InterestOption?
    let location: String?
    let interests: [ProfileInterest]?
    let favoriteSports: [FavoriteSport]?
    let favoriteMusicGenre: MusicGenre?
    let favoriteArtist: String?
    let favoriteBand: String?
    let heightCM: Int?
    let educationLevel: EducationLevel?
    let jobTitle: String?
    let bio: String?
    let instagramHandle: String?
    let isVisible: Bool?
    let reviewStatus: ProfileReviewStatus?
    let subscriptionStatus: SubscriptionStatus?

    var hasValues: Bool {
        displayName != nil ||
            age != nil ||
            gender != nil ||
            interestedIn != nil ||
            location != nil ||
            interests != nil ||
            favoriteSports != nil ||
            favoriteMusicGenre != nil ||
            favoriteArtist != nil ||
            favoriteBand != nil ||
            heightCM != nil ||
            educationLevel != nil ||
            jobTitle != nil ||
            bio != nil ||
            instagramHandle != nil ||
            isVisible != nil ||
            reviewStatus != nil ||
            subscriptionStatus != nil
    }

    enum CodingKeys: String, CodingKey {
        case displayName = "display_name"
        case age
        case gender
        case interestedIn = "interested_in"
        case location
        case interests
        case favoriteSports = "favorite_sports"
        case favoriteMusicGenre = "favorite_music_genre"
        case favoriteArtist = "favorite_artist"
        case favoriteBand = "favorite_band"
        case heightCM = "height_cm"
        case educationLevel = "education_level"
        case jobTitle = "job_title"
        case bio
        case instagramHandle = "instagram_handle"
        case isVisible = "is_visible"
        case reviewStatus = "review_status"
        case subscriptionStatus = "subscription_status"
    }
}

private struct PhotoRow: Codable {
    let id: String
    let profileID: String?
    let imageData: String?
    let storagePath: String?
    let contentType: String?
    let placeholderIndex: Int
    let sortOrder: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case profileID = "profile_id"
        case imageData = "image_data"
        case storagePath = "storage_path"
        case contentType = "content_type"
        case placeholderIndex = "placeholder_index"
        case sortOrder = "sort_order"
    }

    var photoItem: PhotoItem {
        PhotoItem(
            id: id,
            imageData: imageData.flatMap { Foundation.Data(base64Encoded: $0) },
            storagePath: storagePath,
            contentType: contentType,
            placeholderIndex: placeholderIndex
        )
    }
}
