import Foundation

struct OnboardingAnswer: Equatable, Codable {
    var displayName: String = ""
    var age: String = ""
    var gender: GenderOption = .woman
    var interestedIn: InterestOption = .men
    var location: String = ""
    var interests: [ProfileInterest] = []
    var favoriteSports: [FavoriteSport] = []
    var favoriteMusicGenre: MusicGenre = .unspecified
    var favoriteArtist: String = ""
    var favoriteBand: String = ""
    var heightCM: String = ""
    var educationLevel: EducationLevel = .unspecified
    var jobTitle: String = ""
    var bio: String = ""
    var photoItems: [PhotoItem] = []

    var trimmedDisplayName: String {
        displayName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedLocation: String {
        location.trimmingCharacters(in: .whitespacesAndNewlines)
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

    var trimmedBio: String {
        bio.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var ageValue: Int {
        Int(age) ?? 0
    }

    var heightValue: Int? {
        Int(heightCM)
    }

    var selectedCity: SwedenCity? {
        SwedenCity.canonical(from: trimmedLocation)
    }

    var canonicalLocation: String {
        selectedCity?.displayName ?? trimmedLocation
    }

    var isNameValid: Bool {
        trimmedDisplayName.count >= 2
    }

    var isAgeValid: Bool {
        ageValue >= 18 && ageValue <= 99
    }

    var isLocationValid: Bool {
        selectedCity != nil
    }

    var isInterestsValid: Bool {
        interestCount >= 3
    }

    var isProfileDetailsValid: Bool {
        let heightIsValid: Bool
        if heightCM.isEmpty {
            heightIsValid = true
        } else if let heightValue {
            heightIsValid = (140...230).contains(heightValue)
        } else {
            heightIsValid = false
        }

        let jobTitleIsValid = trimmedJobTitle.isEmpty || trimmedJobTitle.count >= 2
        return heightIsValid && jobTitleIsValid
    }

    var isBioValid: Bool {
        trimmedBio.count >= 16
    }

    var hasMinimumPhotos: Bool {
        photoItems.count >= 2
    }

    var bioCharacterCount: Int {
        trimmedBio.count
    }

    var remainingPhotoCount: Int {
        max(0, 2 - photoItems.count)
    }

    var interestCount: Int {
        interests.count + favoriteSports.count + (favoriteMusicGenre == .unspecified ? 0 : 1)
    }

    func normalized() -> OnboardingAnswer {
        var copy = self
        if let city = selectedCity {
            copy.location = city.displayName
        }
        copy.favoriteArtist = trimmedFavoriteArtist
        copy.favoriteBand = trimmedFavoriteBand
        copy.jobTitle = trimmedJobTitle
        return copy
    }
}
