import Foundation

enum MockData {
    static let starterProfile = UserProfile(
        displayName: "",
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
        photoItems: [],
        isVisible: true,
        reviewStatus: .notStarted,
        subscriptionStatus: .free
    )

    static let previewProfile = UserProfile(
        displayName: "Elin",
        age: 28,
        gender: .woman,
        interestedIn: .men,
        location: "Stockholm",
        interests: [.travel, .design, .dinnerDates, .coffee, .art],
        favoriteSports: [.tennis, .skiing],
        favoriteMusicGenre: .indie,
        favoriteArtist: "Lykke Li",
        favoriteBand: "The xx",
        heightCM: 171,
        educationLevel: .master,
        jobTitle: "Brand strategist",
        bio: "Looking for chemistry, composure, and someone who can turn dinner into a story.",
        instagramHandle: "@elin.nord",
        photoItems: [
            PhotoItem.mock(index: 0),
            PhotoItem.mock(index: 1),
            PhotoItem.mock(index: 2)
        ],
        isVisible: true,
        reviewStatus: .approved,
        subscriptionStatus: .premiumYearly
    )

    static let demoOnboardingAnswers = OnboardingAnswer(
        displayName: "Sofia",
        age: "27",
        gender: .woman,
        interestedIn: .men,
        location: "Stockholm",
        interests: [.travel, .liveMusic, .dinnerDates, .hiking],
        favoriteSports: [.padel, .running],
        favoriteMusicGenre: .house,
        favoriteArtist: "Sade",
        favoriteBand: "Fleetwood Mac",
        heightCM: "170",
        educationLevel: .bachelor,
        jobTitle: "Art director",
        bio: "Soft-spoken, selective, and drawn to people who feel grounded in themselves.",
        photoItems: []
    )
}
