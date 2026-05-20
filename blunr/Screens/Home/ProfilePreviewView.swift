import SwiftUI

struct ProfilePreviewView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack {
            ZStack {
                BlunrBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        Text(L10n.Home.profileTitle)
                            .font(BlunrTheme.displayFont(36))
                            .foregroundStyle(BlunrTheme.textPrimary)

                        profileHero

                        NavigationLink {
                            EditPhotosView()
                        } label: {
                            GlassCard {
                                HStack(spacing: 16) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text(L10n.Settings.photosTitle)
                                            .font(BlunrTheme.bodyFont(17, weight: .semibold))
                                            .foregroundStyle(BlunrTheme.textPrimary)

                                        Text(L10n.Settings.photosBody)
                                            .font(BlunrTheme.bodyFont(15))
                                            .foregroundStyle(BlunrTheme.textSecondary)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(BlunrTheme.textMuted)
                                }
                            }
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            EditProfileDetailsView()
                        } label: {
                            GlassCard {
                                HStack(spacing: 16) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text(L10n.Settings.profileDetailsTitle)
                                            .font(BlunrTheme.bodyFont(17, weight: .semibold))
                                            .foregroundStyle(BlunrTheme.textPrimary)

                                        Text(L10n.Settings.profileDetailsBody)
                                            .font(BlunrTheme.bodyFont(15))
                                            .foregroundStyle(BlunrTheme.textSecondary)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(BlunrTheme.textMuted)
                                }
                            }
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            SettingsView()
                        } label: {
                            GlassCard {
                                HStack(spacing: 16) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text(L10n.Settings.title)
                                            .font(BlunrTheme.bodyFont(17, weight: .semibold))
                                            .foregroundStyle(BlunrTheme.textPrimary)

                                        Text(L10n.Settings.languageBody)
                                            .font(BlunrTheme.bodyFont(15))
                                            .foregroundStyle(BlunrTheme.textSecondary)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(BlunrTheme.textMuted)
                                }
                            }
                        }
                        .buttonStyle(.plain)

                        GlassCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(appState.profile.bio.isEmpty ? MockData.previewProfile.bio : appState.profile.bio)
                                    .font(BlunrTheme.bodyFont(16))
                                    .foregroundStyle(BlunrTheme.textSecondary)

                                HStack {
                                    Text(appState.profile.location.isEmpty ? MockData.previewProfile.displayLocation : appState.profile.displayLocation)
                                    Spacer()
                                    StatusBadge(status: appState.profile.reviewStatus)
                                }
                                .font(BlunrTheme.bodyFont(14, weight: .medium))
                                .foregroundStyle(BlunrTheme.textMuted)
                            }
                        }

                        ProfileHighlightsView(profile: effectiveProfile)
                    }
                    .padding(24)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var profileHero: some View {
        let photos = effectiveProfile.photoItems
        let name = effectiveProfile.displayName
        let age = effectiveProfile.age

        return VStack(alignment: .leading, spacing: 12) {
            TabView {
                ForEach(photos) { photo in
                    PhotoPickerTile(photo: photo) {}
                        .frame(height: 360)
                        .padding(.horizontal, 2)
                }
            }
            .frame(height: 360)
            .tabViewStyle(.page(indexDisplayMode: .automatic))

            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(name), \(age)")
                        .font(BlunrTheme.displayFont(30))
                        .foregroundStyle(BlunrTheme.textPrimary)

                    Text(effectiveProfile.instagramHandle)
                        .font(BlunrTheme.bodyFont(15))
                        .foregroundStyle(BlunrTheme.textSecondary)
                }

                Spacer()

                PremiumBadge(status: effectiveProfile.subscriptionStatus)
            }
        }
    }

    private var effectiveProfile: UserProfile {
        let profile = appState.profile
        return profile.displayName.isEmpty ? MockData.previewProfile : profile
    }
}

#Preview {
    ProfilePreviewView()
        .environmentObject(AppState())
}
