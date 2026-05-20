import SwiftUI

struct EditProfileDetailsView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var interests: [ProfileInterest] = []
    @State private var favoriteSports: [FavoriteSport] = []
    @State private var favoriteMusicGenre: MusicGenre = .unspecified
    @State private var favoriteArtist = ""
    @State private var favoriteBand = ""
    @State private var heightCM = ""
    @State private var educationLevel: EducationLevel = .unspecified
    @State private var jobTitle = ""

    private let columns = [GridItem(.adaptive(minimum: 132), spacing: 10, alignment: .leading)]

    var body: some View {
        ZStack {
            BlunrBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    header

                    Text(L10n.Settings.profileDetailsEditorBody)
                        .font(BlunrTheme.bodyFont(16))
                        .foregroundStyle(BlunrTheme.textSecondary)

                    GlassCard {
                        VStack(alignment: .leading, spacing: 20) {
                            sectionTitle(L10n.Onboarding.Label.interests)

                            LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                                ForEach(ProfileInterest.allCases) { interest in
                                    OptionChip(title: interest.titleKey, isSelected: interests.contains(interest)) {
                                        toggleInterest(interest)
                                    }
                                }
                            }
                        }
                    }

                    GlassCard {
                        VStack(alignment: .leading, spacing: 20) {
                            sectionTitle(L10n.Onboarding.Label.favoriteSports)

                            LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                                ForEach(FavoriteSport.allCases) { sport in
                                    OptionChip(title: sport.titleKey, isSelected: favoriteSports.contains(sport)) {
                                        toggleSport(sport)
                                    }
                                }
                            }
                        }
                    }

                    GlassCard {
                        VStack(alignment: .leading, spacing: 20) {
                            sectionTitle(L10n.Onboarding.Label.favoriteMusic)

                            LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                                ForEach(MusicGenre.allCases.filter { $0 != .unspecified }) { genre in
                                    OptionChip(title: genre.titleKey, isSelected: favoriteMusicGenre == genre) {
                                        favoriteMusicGenre = favoriteMusicGenre == genre ? .unspecified : genre
                                        Haptics.selection()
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
                        }
                    }

                    GlassCard {
                        VStack(alignment: .leading, spacing: 20) {
                            BlunrTextField(
                                title: L10n.Onboarding.Placeholder.height,
                                text: $heightCM,
                                keyboardType: .numberPad,
                                textInputAutocapitalization: .never
                            )

                            VStack(alignment: .leading, spacing: 12) {
                                sectionTitle(L10n.Onboarding.Label.education)

                                LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                                    ForEach(EducationLevel.allCases.filter { $0 != .unspecified }) { level in
                                        OptionChip(title: level.titleKey, isSelected: educationLevel == level) {
                                            educationLevel = educationLevel == level ? .unspecified : level
                                            Haptics.selection()
                                        }
                                    }
                                }
                            }

                            BlunrTextField(
                                title: L10n.Onboarding.Placeholder.jobTitle,
                                text: $jobTitle,
                                textInputAutocapitalization: .words
                            )
                        }
                    }

                    if let message = appState.authErrorMessage {
                        GlassCard(padding: 14) {
                            Text(verbatim: message)
                                .font(BlunrTheme.bodyFont(14, weight: .medium))
                                .foregroundStyle(BlunrTheme.warning)
                        }
                    }

                    PrimaryButton(
                        title: L10n.Settings.profileDetailsSave,
                        isDisabled: !canSave,
                        isLoading: appState.isBusy
                    ) {
                        Task {
                            let didSave = await appState.updatePersonalization(
                                interests: interests,
                                favoriteSports: favoriteSports,
                                favoriteMusicGenre: favoriteMusicGenre,
                                favoriteArtist: favoriteArtist,
                                favoriteBand: favoriteBand,
                                heightCM: normalizedHeightCM,
                                educationLevel: educationLevel,
                                jobTitle: jobTitle
                            )
                            if didSave {
                                dismiss()
                            }
                        }
                    }
                }
                .padding(24)
            }
        }
        .onAppear {
            applyProfile(appState.profile)
        }
    }

    private var header: some View {
        HStack(spacing: 16) {
            Button {
                dismiss()
                Haptics.selection()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(BlunrTheme.textPrimary)
                    .frame(width: 42, height: 42)
                    .background(
                        Circle()
                            .fill(Color.white.opacity(0.06))
                    )
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)

            Text(L10n.Settings.profileDetailsEditorTitle)
                .font(BlunrTheme.displayFont(34))
                .foregroundStyle(BlunrTheme.textPrimary)

            Spacer()
        }
    }

    private var normalizedHeightCM: Int? {
        let trimmed = heightCM.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return Int(trimmed)
    }

    private var canSave: Bool {
        let profile = appState.profile
        return interests != profile.interests ||
            favoriteSports != profile.favoriteSports ||
            favoriteMusicGenre != profile.favoriteMusicGenre ||
            favoriteArtist.trimmingCharacters(in: .whitespacesAndNewlines) != profile.trimmedFavoriteArtist ||
            favoriteBand.trimmingCharacters(in: .whitespacesAndNewlines) != profile.trimmedFavoriteBand ||
            normalizedHeightCM != profile.heightCM ||
            educationLevel != profile.educationLevel ||
            jobTitle.trimmingCharacters(in: .whitespacesAndNewlines) != profile.trimmedJobTitle
    }

    private func applyProfile(_ profile: UserProfile) {
        interests = profile.interests
        favoriteSports = profile.favoriteSports
        favoriteMusicGenre = profile.favoriteMusicGenre
        favoriteArtist = profile.trimmedFavoriteArtist
        favoriteBand = profile.trimmedFavoriteBand
        heightCM = profile.heightCM.map(String.init) ?? ""
        educationLevel = profile.educationLevel
        jobTitle = profile.trimmedJobTitle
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
        Haptics.selection()
    }

    private func toggleSport(_ sport: FavoriteSport) {
        if favoriteSports.contains(sport) {
            favoriteSports.removeAll { $0 == sport }
        } else {
            favoriteSports.append(sport)
        }
        Haptics.selection()
    }
}

#Preview {
    EditProfileDetailsView()
        .environmentObject(AppState())
}
