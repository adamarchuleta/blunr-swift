import SwiftUI

struct ExploreView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack {
            ZStack {
                BlunrBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        TopBar(title: L10n.Explore.title) {
                            if appState.effectiveSubscriptionStatus == .free {
                                premiumCTA
                            }
                        }

                        Text(L10n.Explore.subtitle)
                            .font(BlunrTheme.bodyFont(16))
                            .foregroundStyle(BlunrTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)

                        if let city = appState.profile.city {
                            HStack(spacing: 8) {
                                Image(systemName: "location.fill")
                                    .foregroundStyle(BlunrTheme.blush)
                                Text(L10n.Explore.basedIn)
                                    .font(BlunrTheme.bodyFont(13, weight: .semibold))
                                    .foregroundStyle(BlunrTheme.textMuted)
                                Text(verbatim: city.displayName)
                                    .font(BlunrTheme.bodyFont(14, weight: .semibold))
                                    .foregroundStyle(BlunrTheme.textPrimary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                                    .truncationMode(.tail)
                            }
                        }

                        GlassCard(padding: 14) {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(L10n.Explore.radiusTitle)
                                    .font(BlunrTheme.bodyFont(13, weight: .semibold))
                                    .foregroundStyle(BlunrTheme.textMuted)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(DiscoveryRadius.allCases) { radius in
                                            OptionChip(title: radius.titleKey, isSelected: appState.selectedDiscoveryRadius == radius) {
                                                Task {
                                                    await appState.selectDiscoveryRadius(radius)
                                                }
                                            }
                                        }
                                    }
                                    .padding(.vertical, 1)
                                }
                            }
                        }

                        if let message = appState.homeDataErrorMessage {
                            GlassCard(padding: 14) {
                                Text(verbatim: message)
                                    .font(BlunrTheme.bodyFont(14, weight: .medium))
                                    .foregroundStyle(BlunrTheme.warning)
                            }
                        }

                        if appState.exploreSections.isEmpty {
                            EmptyStateView(
                                title: L10n.Explore.emptyTitle,
                                bodyText: L10n.Explore.emptyBody,
                                systemImage: "square.grid.2x2"
                            )
                        } else {
                            ForEach(appState.exploreSections) { section in
                                sectionRail(section)
                            }
                        }
                    }
                    .padding(24)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func sectionRail(_ section: ExploreSection) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(section.id.titleKey)
                        .font(BlunrTheme.displayFont(24))
                        .foregroundStyle(BlunrTheme.textPrimary)

                    Text("\(section.profiles.count)")
                        .font(BlunrTheme.bodyFont(12, weight: .semibold))
                        .foregroundStyle(BlunrTheme.blush)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            Capsule(style: .continuous)
                                .fill(BlunrTheme.blush.opacity(0.12))
                        )
                }

                Text(section.id.subtitleKey)
                    .font(BlunrTheme.bodyFont(14))
                    .foregroundStyle(BlunrTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(section.profiles) { profile in
                            NavigationLink {
                                ProfileDetailView(profile: profile)
                            } label: {
                                ExploreProfileCard(profile: profile)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }
}

private extension ExploreView {
    var premiumCTA: some View {
        Button {
            appState.selectedHomeTab = .premium
            Haptics.selection()
        } label: {
            Text(L10n.CTA.getPremium)
                .font(BlunrTheme.bodyFont(12, weight: .semibold))
                .foregroundStyle(BlunrTheme.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    Capsule(style: .continuous)
                        .fill(BlunrTheme.primaryGradient)
                )
        }
        .buttonStyle(.plain)
    }
}

private struct ExploreProfileCard: View {
    let profile: UserProfile

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            profilePhoto
                .frame(width: 236, height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )

            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 10) {
                    Text("\(profile.firstNameOrFallback), \(profile.age)")
                        .font(BlunrTheme.displayFont(24))
                        .foregroundStyle(BlunrTheme.textPrimary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.74)
                        .fixedSize(horizontal: false, vertical: true)
                        .layoutPriority(1)

                    PremiumBadge(status: profile.subscriptionStatus)
                }

                Text(profile.displayLocation)
                    .font(BlunrTheme.bodyFont(13, weight: .medium))
                    .foregroundStyle(BlunrTheme.textMuted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .truncationMode(.tail)

                if !profileSummaryTags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(profileSummaryTags, id: \.self) { tag in
                                Text(verbatim: tag)
                                    .font(BlunrTheme.bodyFont(11, weight: .semibold))
                                    .foregroundStyle(BlunrTheme.blush)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule(style: .continuous)
                                            .fill(BlunrTheme.blush.opacity(0.1))
                                    )
                            }
                        }
                    }
                }

                Text(profile.bio)
                    .font(BlunrTheme.bodyFont(14))
                    .foregroundStyle(BlunrTheme.textSecondary)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(width: 236, alignment: .leading)
    }

    @ViewBuilder
    private var profilePhoto: some View {
        if let photo = profile.firstPhoto, let data = photo.imageData, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else if let photo = profile.firstPhoto, let imageURL = photo.imageURL, let url = URL(string: imageURL) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    fallbackPhoto
                case .empty:
                    ZStack {
                        Color.white.opacity(0.02)
                        ProgressView()
                            .tint(BlunrTheme.blush)
                    }
                @unknown default:
                    fallbackPhoto
                }
            }
        } else {
            fallbackPhoto
        }
    }

    private var fallbackPhoto: some View {
        ZStack {
            LinearGradient(
                colors: [BlunrTheme.backgroundTertiary, BlunrTheme.backgroundSecondary],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: "sparkles")
                .font(.system(size: 28, weight: .medium))
                .foregroundStyle(BlunrTheme.textPrimary)
        }
    }

    private var profileSummaryTags: [String] {
        var tags: [String] = []

        if let firstSport = profile.localizedFavoriteSportTitles.first {
            tags.append(firstSport)
        }

        if profile.favoriteMusicGenre != .unspecified {
            tags.append(profile.favoriteMusicGenre.titleKey.localized)
        }

        if let firstInterest = profile.localizedInterestTitles.first, !tags.contains(firstInterest) {
            tags.append(firstInterest)
        }

        if let height = profile.displayHeight {
            tags.append(height)
        }

        return Array(tags.prefix(3))
    }
}

#Preview {
    ExploreView()
        .environmentObject(AppState())
}
