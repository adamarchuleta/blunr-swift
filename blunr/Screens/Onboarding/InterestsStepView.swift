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

    private let columns = [GridItem(.adaptive(minimum: 118), spacing: 10, alignment: .leading)]

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                SignalConstellationHeader(
                    title: L10n.Onboarding.Step.interestsTitle,
                    subtitle: L10n.Onboarding.Step.interestsSubtitle,
                    systemImage: "sparkles",
                    metricText: countText
                )

                SignalSection(
                    title: L10n.Onboarding.Label.interests,
                    systemImage: "square.grid.3x3.fill",
                    count: interests.count
                ) {
                    LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                        ForEach(ProfileInterest.allCases) { interest in
                            SignalTile(title: interest.titleKey, systemImage: interest.signalIcon, isSelected: interests.contains(interest)) {
                                toggleInterest(interest)
                            }
                        }
                    }
                }

                SignalSection(
                    title: L10n.Onboarding.Label.favoriteSports,
                    systemImage: "figure.run",
                    count: favoriteSports.count
                ) {
                    LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                        ForEach(FavoriteSport.allCases) { sport in
                            SignalTile(title: sport.titleKey, systemImage: sport.signalIcon, isSelected: favoriteSports.contains(sport)) {
                                toggleSport(sport)
                            }
                        }
                    }
                }

                SignalSection(
                    title: L10n.Onboarding.Label.favoriteMusic,
                    systemImage: "waveform",
                    count: favoriteMusicGenre == .unspecified ? 0 : 1
                ) {
                    LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                        ForEach(MusicGenre.allCases.filter { $0 != .unspecified }) { genre in
                            SignalTile(title: genre.titleKey, systemImage: genre.signalIcon, isSelected: favoriteMusicGenre == genre) {
                                favoriteMusicGenre = favoriteMusicGenre == genre ? .unspecified : genre
                            }
                        }
                    }
                }

                SignalInputDeck(title: L10n.Onboarding.Label.favoriteMusic, systemImage: "music.note.list") {
                    VStack(spacing: 12) {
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
                    }
                }

                ValidationNote(text: note, tone: noteTone, trailingText: countText)
            }
        }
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
