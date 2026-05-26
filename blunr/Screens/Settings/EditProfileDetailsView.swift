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

    private let columns = [GridItem(.adaptive(minimum: 118), spacing: 10, alignment: .leading)]

    var body: some View {
        ZStack {
            BlunrBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    header

                    SignalConstellationHeader(
                        title: L10n.Onboarding.Step.interestsTitle,
                        subtitle: L10n.Settings.profileDetailsEditorBody,
                        systemImage: "sparkles.rectangle.stack.fill",
                        metricText: "\(interests.count + favoriteSports.count + (favoriteMusicGenre == .unspecified ? 0 : 1))"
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
                        VStack(alignment: .leading, spacing: 14) {
                            LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                                ForEach(MusicGenre.allCases.filter { $0 != .unspecified }) { genre in
                                    SignalTile(title: genre.titleKey, systemImage: genre.signalIcon, isSelected: favoriteMusicGenre == genre) {
                                        favoriteMusicGenre = favoriteMusicGenre == genre ? .unspecified : genre
                                        Haptics.selection()
                                    }
                                }
                            }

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
                    }

                    SignalInputDeck(title: L10n.Onboarding.Step.detailsTitle, systemImage: "person.text.rectangle.fill") {
                        VStack(alignment: .leading, spacing: 20) {
                            BlunrTextField(
                                title: L10n.Onboarding.Placeholder.height,
                                text: $heightCM,
                                keyboardType: .numberPad,
                                textInputAutocapitalization: .never
                            )

                            VStack(alignment: .leading, spacing: 12) {
                                Text(L10n.Onboarding.Label.education)
                                    .font(BlunrTheme.bodyFont(13, weight: .semibold))
                                    .foregroundStyle(BlunrTheme.textMuted)

                                LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                                    ForEach(EducationLevel.allCases.filter { $0 != .unspecified }) { level in
                                        SignalTile(title: level.titleKey, systemImage: level.signalIcon, isSelected: educationLevel == level) {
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
                                Keyboard.dismiss()
                                dismiss()
                            }
                        }
                    }
                }
                .padding(24)
                .padding(.bottom, 112)
            }
            .interactiveKeyboardDismissal()
        }
        .dismissKeyboardOnBackgroundTap()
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
