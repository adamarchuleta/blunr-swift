import SwiftUI

struct ProfileHighlightsView: View {
    let profile: UserProfile

    private let columns = [GridItem(.adaptive(minimum: 140), spacing: 10, alignment: .leading)]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if !facts.isEmpty {
                GlassCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(L10nKey("profile.section.details"))
                            .font(BlunrTheme.bodyFont(16, weight: .semibold))
                            .foregroundStyle(BlunrTheme.textPrimary)

                        LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                            ForEach(facts, id: \.title) { fact in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(verbatim: fact.title)
                                        .font(BlunrTheme.bodyFont(12, weight: .semibold))
                                        .foregroundStyle(BlunrTheme.blush)
                                        .tracking(0.8)

                                    Text(verbatim: fact.value)
                                        .font(BlunrTheme.bodyFont(15, weight: .medium))
                                        .foregroundStyle(BlunrTheme.textPrimary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .fill(Color.white.opacity(0.04))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                                )
                            }
                        }
                    }
                }
            }

            if !profile.localizedInterestTitles.isEmpty {
                GlassCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(L10nKey("profile.section.interests"))
                            .font(BlunrTheme.bodyFont(16, weight: .semibold))
                            .foregroundStyle(BlunrTheme.textPrimary)

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 10, alignment: .leading)], alignment: .leading, spacing: 10) {
                            ForEach(profile.localizedInterestTitles, id: \.self) { interest in
                                interestPill(title: interest)
                            }
                        }
                    }
                }
            }
        }
    }

    private var facts: [(title: String, value: String)] {
        var values: [(String, String)] = []
        if let height = profile.displayHeight {
            values.append((L10nKey("profile.fact.height").localized, height))
        }
        if profile.educationLevel != .unspecified {
            values.append((L10nKey("profile.fact.education").localized, profile.educationLevel.titleKey.localized))
        }
        if !profile.trimmedJobTitle.isEmpty {
            values.append((L10nKey("profile.fact.work").localized, profile.trimmedJobTitle))
        }
        if !profile.localizedFavoriteSportTitles.isEmpty {
            values.append((L10nKey("profile.fact.sports").localized, profile.localizedFavoriteSportTitles.joined(separator: ", ")))
        }
        if profile.favoriteMusicGenre != .unspecified {
            values.append((L10nKey("profile.fact.music").localized, profile.favoriteMusicGenre.titleKey.localized))
        }
        if !profile.trimmedFavoriteArtist.isEmpty {
            values.append((L10nKey("profile.fact.artist").localized, profile.trimmedFavoriteArtist))
        }
        if !profile.trimmedFavoriteBand.isEmpty {
            values.append((L10nKey("profile.fact.band").localized, profile.trimmedFavoriteBand))
        }
        return values
    }

    private func interestPill(title: String) -> some View {
        Text(verbatim: title)
            .font(BlunrTheme.bodyFont(14, weight: .semibold))
            .foregroundStyle(BlunrTheme.textPrimary)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
    }
}
