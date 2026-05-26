import SwiftUI

struct MaleDiscoverView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack {
            ZStack {
                BlunrBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        TopBar(title: L10n.Discover.title) {
                            if appState.effectiveSubscriptionStatus == .free {
                                premiumCTA
                            }
                        }

                        Text(L10n.Discover.subtitle)
                            .font(BlunrTheme.bodyFont(16))
                            .foregroundStyle(BlunrTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)

                        if let city = appState.profile.city {
                            HStack(spacing: 8) {
                                Image(systemName: "location.fill")
                                    .foregroundStyle(BlunrTheme.blush)
                                Text(L10n.Discover.basedIn)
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
                                Text(L10n.Discover.radiusTitle)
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

                        if appState.discoveryProfiles.isEmpty {
                            EmptyStateView(
                                title: L10n.Discover.emptyTitle,
                                bodyText: emptyStateBody,
                                systemImage: "sparkles.slash"
                            )
                        } else {
                            HStack(spacing: 4) {
                                Text(L10n.Discover.availableNow)
                                Text("•")
                                Text("\(appState.discoveryProfiles.count)")
                            }
                            .font(BlunrTheme.bodyFont(13, weight: .semibold))
                            .foregroundStyle(BlunrTheme.blush)

                            ForEach(appState.discoveryProfiles) { candidate in
                                candidateCard(candidate)
                            }
                        }
                    }
                    .padding(24)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func candidateHero(_ profile: UserProfile, reasons: [L10nKey]) -> some View {
        ZStack(alignment: .bottomLeading) {
            TabView {
                if profile.photoItems.isEmpty {
                    PhotoPickerTile(photo: nil, height: 438)
                } else {
                    ForEach(profile.photoItems) { photo in
                        PhotoPickerTile(photo: photo, height: 438)
                    }
                }
            }
            .frame(height: 438)
            .tabViewStyle(.page(indexDisplayMode: .automatic))

            LinearGradient(
                colors: [
                    Color.black.opacity(0),
                    Color.black.opacity(0.12),
                    Color.black.opacity(0.58),
                    Color.black.opacity(0.78)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .allowsHitTesting(false)

            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 10) {
                    Text("\(profile.firstNameOrFallback), \(profile.age)")
                        .font(BlunrTheme.displayFont(30))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.72)
                        .fixedSize(horizontal: false, vertical: true)
                        .layoutPriority(1)

                    PremiumBadge(status: profile.subscriptionStatus)
                }

                Text(profile.displayLocation)
                    .font(BlunrTheme.bodyFont(14, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.84))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .truncationMode(.tail)

                if !reasons.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(reasons.enumerated()), id: \.offset) { item in
                                DiscoveryReasonPill(title: item.element)
                            }
                        }
                    }
                }

                Text(profile.bio)
                    .font(BlunrTheme.bodyFont(15))
                    .foregroundStyle(Color.white.opacity(0.94))
                    .lineLimit(3)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 20)
            .padding(.top, 36)
        }
    }

    private func candidateCard(_ candidate: UserProfile) -> some View {
        let reasons = discoveryReasons(for: candidate)

        return ZStack(alignment: .topTrailing) {
            NavigationLink {
                ProfileDetailView(profile: candidate)
            } label: {
                GlassCard(padding: 14) {
                    VStack(alignment: .leading, spacing: 10) {
                        candidateHero(candidate, reasons: reasons)
                        HStack {
                            Spacer()
                            Image(systemName: "arrow.right")
                                .foregroundStyle(BlunrTheme.textMuted)
                        }
                    }
                }
            }
            .buttonStyle(.plain)

            passButton(for: candidate)
                .padding(16)
        }
    }

    private func passButton(for candidate: UserProfile) -> some View {
        Button {
            Task {
                await appState.passDiscoveryProfile(candidate)
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                Text(L10n.CTA.pass)
                    .font(BlunrTheme.bodyFont(12, weight: .semibold))
            }
            .foregroundStyle(BlunrTheme.textPrimary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule(style: .continuous)
                    .fill(Color.black.opacity(0.42))
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(appState.isBusy)
        .accessibilityLabel(Text(L10n.CTA.pass))
    }

    private var emptyStateBody: L10nKey {
        switch appState.selectedDiscoveryRadius {
        case .sameCity:
            return L10n.Discover.emptySameCityBody
        case .nearbyCities:
            return L10n.Discover.emptyNearbyBody
        case .anywhereInSweden:
            return L10n.Discover.emptyBody
        }
    }

    private func discoveryReasons(for candidate: UserProfile) -> [L10nKey] {
        var reasons: [L10nKey] = []

        if appState.profile.city == candidate.city {
            reasons.append(L10n.Discover.reasonSameCity)
        } else if let viewerCity = appState.profile.city,
                  let candidateCity = candidate.city,
                  viewerCity.region == candidateCity.region {
            reasons.append(L10n.Discover.reasonNearby)
        }

        if candidate.isFreshDiscoveryCandidate {
            reasons.append(L10n.Discover.reasonNew)
        }

        return reasons
    }
}

private extension MaleDiscoverView {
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

private struct DiscoveryReasonPill: View {
    let title: L10nKey

    var body: some View {
        Text(title)
            .font(BlunrTheme.bodyFont(12, weight: .semibold))
            .foregroundStyle(BlunrTheme.blush)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(
                Capsule(style: .continuous)
                    .fill(BlunrTheme.blush.opacity(0.11))
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(BlunrTheme.blush.opacity(0.24), lineWidth: 1)
            )
    }
}

#Preview {
    MaleDiscoverView()
        .environmentObject(AppState())
}
