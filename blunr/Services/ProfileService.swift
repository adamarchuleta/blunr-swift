import Foundation

protocol ProfileServicing {
    func makeStarterProfile() -> UserProfile
    func fetchProfile(id: String) async throws -> UserProfile
    func updatingInstagram(handle: String, for profile: UserProfile) async throws -> UserProfile
    func applying(onboarding: OnboardingAnswer, to profile: UserProfile) async throws -> UserProfile
    func updatePersonalization(
        interests: [ProfileInterest],
        favoriteSports: [FavoriteSport],
        favoriteMusicGenre: MusicGenre,
        favoriteArtist: String,
        favoriteBand: String,
        heightCM: Int?,
        educationLevel: EducationLevel,
        jobTitle: String,
        for profile: UserProfile
    ) async throws -> UserProfile
    func updatePhotoItems(_ photoItems: [PhotoItem], for profile: UserProfile) async throws -> UserProfile
    func updateVisibility(_ isVisible: Bool, for profile: UserProfile) async throws -> UserProfile
    func updateSubscription(_ status: SubscriptionStatus, for profile: UserProfile) async throws -> UserProfile
    func deleteAccount(for profile: UserProfile) async throws
}

struct NetworkProfileService: ProfileServicing {
    private let client = BackendClient()

    func makeStarterProfile() -> UserProfile {
        MockData.starterProfile
    }

    func fetchProfile(id: String) async throws -> UserProfile {
        if LocalSessionMode.currentUserID == id, let profile = LocalProfileStore.load(userID: id) {
            return profile
        }
        do {
            let profile: UserProfile = try await client.requestWithoutBody("profiles/\(id)")
            LocalProfileStore.save(profile)
            return profile
        } catch {
            if await SupabaseProfileStore.currentAuthenticatedUserID() == id {
                let profile = try await SupabaseProfileStore.ensureCurrentProfile()
                LocalProfileStore.save(profile)
                return profile
            }
            throw error
        }
    }

    func updatingInstagram(handle: String, for profile: UserProfile) async throws -> UserProfile {
        let normalized = handle.trimmingCharacters(in: .whitespacesAndNewlines)
        let nextStatus: ProfileReviewStatus = switch profile.reviewStatus {
        case .notStarted, .instagramRequired:
            .onboardingIncomplete
        default:
            profile.reviewStatus
        }

        if shouldUseLocalProfile(profile.id) {
            var updated = profile
            updated.instagramHandle = normalized.hasPrefix("@") ? normalized : "@\(normalized)"
            updated.reviewStatus = nextStatus
            LocalProfileStore.save(updated)
            return updated
        }

        let updated = try await patch(
            profileID: profile.id,
            payload: [
                "instagramHandle": .string(normalized.hasPrefix("@") ? normalized : "@\(normalized)"),
                "reviewStatus": .string(nextStatus.rawValue)
            ]
        )
        LocalProfileStore.save(updated)
        return updated
    }

    func applying(onboarding: OnboardingAnswer, to profile: UserProfile) async throws -> UserProfile {
        struct OnboardingRequest: Encodable {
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
            let heightCM: Int
            let educationLevel: EducationLevel
            let jobTitle: String
            let bio: String
            let photoItems: [PhotoItem]
        }

        let normalized = onboarding.normalized()

        if shouldUseLocalProfile(profile.id) {
            var updated = profile
            updated.displayName = normalized.trimmedDisplayName
            updated.age = normalized.ageValue
            updated.gender = normalized.gender
            updated.interestedIn = normalized.interestedIn
            updated.location = normalized.canonicalLocation
            updated.interests = normalized.interests
            updated.favoriteSports = normalized.favoriteSports
            updated.favoriteMusicGenre = normalized.favoriteMusicGenre
            updated.favoriteArtist = normalized.trimmedFavoriteArtist
            updated.favoriteBand = normalized.trimmedFavoriteBand
            updated.heightCM = normalized.heightValue
            updated.educationLevel = normalized.educationLevel
            updated.jobTitle = normalized.trimmedJobTitle
            updated.bio = normalized.trimmedBio
            updated.photoItems = normalized.photoItems
            updated.reviewStatus = .underReview
            LocalProfileStore.save(updated)
            return updated
        }

        let updated: UserProfile = try await client.request(
            "profiles/\(profile.id)/onboarding",
            method: "POST",
            body: OnboardingRequest(
                displayName: normalized.trimmedDisplayName,
                age: normalized.ageValue,
                gender: normalized.gender,
                interestedIn: normalized.interestedIn,
                location: normalized.canonicalLocation,
                interests: normalized.interests,
                favoriteSports: normalized.favoriteSports,
                favoriteMusicGenre: normalized.favoriteMusicGenre,
                favoriteArtist: normalized.trimmedFavoriteArtist,
                favoriteBand: normalized.trimmedFavoriteBand,
                heightCM: normalized.heightValue ?? 0,
                educationLevel: normalized.educationLevel,
                jobTitle: normalized.trimmedJobTitle,
                bio: normalized.trimmedBio,
                photoItems: normalized.photoItems
            )
        )
        LocalProfileStore.save(updated)
        return updated
    }

    func updateVisibility(_ isVisible: Bool, for profile: UserProfile) async throws -> UserProfile {
        if shouldUseLocalProfile(profile.id) {
            var updated = profile
            updated.isVisible = isVisible
            LocalProfileStore.save(updated)
            return updated
        }
        let updated = try await patch(profileID: profile.id, payload: ["isVisible": .bool(isVisible)])
        LocalProfileStore.save(updated)
        return updated
    }

    func updatePersonalization(
        interests: [ProfileInterest],
        favoriteSports: [FavoriteSport],
        favoriteMusicGenre: MusicGenre,
        favoriteArtist: String,
        favoriteBand: String,
        heightCM: Int?,
        educationLevel: EducationLevel,
        jobTitle: String,
        for profile: UserProfile
    ) async throws -> UserProfile {
        let trimmedFavoriteArtist = favoriteArtist.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedFavoriteBand = favoriteBand.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedJobTitle = jobTitle.trimmingCharacters(in: .whitespacesAndNewlines)

        if shouldUseLocalProfile(profile.id) {
            var updated = profile
            updated.interests = interests
            updated.favoriteSports = favoriteSports
            updated.favoriteMusicGenre = favoriteMusicGenre
            updated.favoriteArtist = trimmedFavoriteArtist
            updated.favoriteBand = trimmedFavoriteBand
            updated.heightCM = heightCM
            updated.educationLevel = educationLevel
            updated.jobTitle = trimmedJobTitle
            LocalProfileStore.save(updated)
            return updated
        }

        struct PersonalizationPatchRequest: Encodable {
            let interests: [ProfileInterest]
            let favoriteSports: [FavoriteSport]
            let favoriteMusicGenre: MusicGenre
            let favoriteArtist: String
            let favoriteBand: String
            let heightCM: Int?
            let educationLevel: EducationLevel
            let jobTitle: String
        }

        let updated: UserProfile = try await client.request(
            "profiles/\(profile.id)",
            method: "PATCH",
            body: PersonalizationPatchRequest(
                interests: interests,
                favoriteSports: favoriteSports,
                favoriteMusicGenre: favoriteMusicGenre,
                favoriteArtist: trimmedFavoriteArtist,
                favoriteBand: trimmedFavoriteBand,
                heightCM: heightCM,
                educationLevel: educationLevel,
                jobTitle: trimmedJobTitle
            )
        )
        LocalProfileStore.save(updated)
        return updated
    }

    func updateSubscription(_ status: SubscriptionStatus, for profile: UserProfile) async throws -> UserProfile {
        if shouldUseLocalProfile(profile.id) {
            var updated = profile
            updated.subscriptionStatus = status
            LocalProfileStore.save(updated)
            return updated
        }
        let updated = try await patch(profileID: profile.id, payload: ["subscriptionStatus": .string(status.rawValue)])
        LocalProfileStore.save(updated)
        return updated
    }

    func updatePhotoItems(_ photoItems: [PhotoItem], for profile: UserProfile) async throws -> UserProfile {
        let normalized = normalizedPhotoItems(photoItems)

        if shouldUseLocalProfile(profile.id) {
            var updated = profile
            updated.photoItems = normalized
            LocalProfileStore.save(updated)
            return updated
        }

        struct PhotoItemsPatchRequest: Encodable {
            let photoItems: [PhotoItem]
        }

        let updated: UserProfile = try await client.request(
            "profiles/\(profile.id)",
            method: "PATCH",
            body: PhotoItemsPatchRequest(photoItems: normalized)
        )
        LocalProfileStore.save(updated)
        return updated
    }

    func deleteAccount(for profile: UserProfile) async throws {
        if shouldUseLocalProfile(profile.id) {
            LocalProfileStore.delete(userID: profile.id)
            return
        }

        struct DeleteAccountResponse: Decodable {
            let deleted: Bool
        }

        _ = try await client.requestWithoutBody(
            "profiles/\(profile.id)",
            method: "DELETE"
        ) as DeleteAccountResponse
        LocalProfileStore.delete(userID: profile.id)
    }

    private func patch(profileID: String, payload: [String: StringEncodable]) async throws -> UserProfile {
        try await client.request("profiles/\(profileID)", method: "PATCH", body: payload)
    }

    private func shouldUseLocalProfile(_ profileID: String) -> Bool {
        LocalSessionMode.currentUserID == profileID
    }

    private func normalizedPhotoItems(_ photoItems: [PhotoItem]) -> [PhotoItem] {
        photoItems.enumerated().map { index, item in
            var copy = item
            copy.placeholderIndex = index
            return copy
        }
    }
}

private enum StringEncodable: Encodable {
    case string(String)
    case bool(Bool)

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let value):
            try container.encode(value)
        case .bool(let value):
            try container.encode(value)
        }
    }
}
