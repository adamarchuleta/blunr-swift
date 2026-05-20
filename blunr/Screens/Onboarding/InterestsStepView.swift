import SwiftUI

struct InterestsStepView: View {
    @Binding var interests: [ProfileInterest]
    @Binding var favoriteSports: [FavoriteSport]
    @Binding var favoriteMusicGenre: MusicGenre
    @Binding var favoriteArtist: String
    @Binding var favoriteBand: String
    let note: L10nKey
    let noteTone: ValidationTone
    let countText: String

    private let columns = [GridItem(.adaptive(minimum: 132), spacing: 10, alignment: .leading)]

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 20) {
                Text(L10n.Onboarding.Step.interestsTitle)
                    .font(BlunrTheme.displayFont(34))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(L10n.Onboarding.Step.interestsSubtitle)
                    .font(BlunrTheme.bodyFont(16))
                    .foregroundStyle(BlunrTheme.textSecondary)

                VStack(alignment: .leading, spacing: 12) {
                    sectionTitle(L10n.Onboarding.Label.interests)

                    LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                        ForEach(ProfileInterest.allCases) { interest in
                            OptionChip(title: interest.titleKey, isSelected: interests.contains(interest)) {
                                toggleInterest(interest)
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    sectionTitle(L10n.Onboarding.Label.favoriteSports)

                    LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                        ForEach(FavoriteSport.allCases) { sport in
                            OptionChip(title: sport.titleKey, isSelected: favoriteSports.contains(sport)) {
                                toggleSport(sport)
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    sectionTitle(L10n.Onboarding.Label.favoriteMusic)

                    LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                        ForEach(MusicGenre.allCases.filter { $0 != .unspecified }) { genre in
                            OptionChip(title: genre.titleKey, isSelected: favoriteMusicGenre == genre) {
                                favoriteMusicGenre = favoriteMusicGenre == genre ? .unspecified : genre
                            }
                        }
                    }
                }

                BlunrTextField(
                    title: L10n.Onboarding.Placeholder.favoriteArtist,
                    text: $favoriteArtist,
                    textInputAutocapitalization: .words
                )

                BlunrTextField(
                    title: L10n.Onboarding.Placeholder.favoriteBand,
                    text: $favoriteBand,
                    textInputAutocapitalization: .words
                )

                ValidationNote(text: note, tone: noteTone, trailingText: countText)
            }
        }
    }

    private func sectionTitle(_ key: L10nKey) -> some View {
        Text(key)
            .font(BlunrTheme.bodyFont(13, weight: .semibold))
            .foregroundStyle(BlunrTheme.textMuted)
    }

    private func toggleInterest(_ interest: ProfileInterest) {
        if interests.contains(interest) {
            interests.removeAll { $0 == interest }
        } else {
            interests.append(interest)
        }
    }

    private func toggleSport(_ sport: FavoriteSport) {
        if favoriteSports.contains(sport) {
            favoriteSports.removeAll { $0 == sport }
        } else {
            favoriteSports.append(sport)
        }
    }
}
