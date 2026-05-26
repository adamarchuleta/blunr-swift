import SwiftUI

struct MatchesPlaceholderView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack {
            ZStack {
                BlunrBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        TopBar(title: L10n.Matches.title) {
                            Text("\(appState.matches.count)")
                                .font(BlunrTheme.bodyFont(14, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(BlunrTheme.primaryGradient))
                        }

                        Text(L10n.Matches.subtitle)
                            .font(BlunrTheme.bodyFont(16))
                            .foregroundStyle(BlunrTheme.textSecondary)

                        if appState.matches.isEmpty {
                            EmptyStateView(
                                title: L10n.Matches.emptyTitle,
                                bodyText: L10n.Matches.emptyBody,
                                systemImage: "person.2.slash"
                            )
                        } else {
                            ForEach(appState.matches) { match in
                                NavigationLink {
                                    MatchChatView(match: match)
                                } label: {
                                    GlassCard {
                                        HStack(spacing: 16) {
                                            PhotoPickerTile(photo: match.otherProfile?.firstPhoto) {}
                                                .frame(width: 116, height: 136)

                                            VStack(alignment: .leading, spacing: 10) {
                                                HStack(alignment: .top) {
                                                    Text("\(match.otherProfile?.firstNameOrFallback ?? "Member"), \(match.otherProfile?.age ?? 0)")
                                                        .font(BlunrTheme.bodyFont(18, weight: .semibold))
                                                        .foregroundStyle(BlunrTheme.textPrimary)

                                                    Spacer(minLength: 8)

                                                    if let activity = activityTimestamp(for: match) {
                                                        Text(verbatim: activity)
                                                            .font(BlunrTheme.bodyFont(12, weight: .semibold))
                                                            .foregroundStyle(BlunrTheme.textMuted)
                                                    }
                                                }

                                                Text(match.otherProfile?.displayLocation ?? "")
                                                    .font(BlunrTheme.bodyFont(14, weight: .medium))
                                                    .foregroundStyle(BlunrTheme.textMuted)

                                                Text(previewText(for: match))
                                                    .font(BlunrTheme.bodyFont(14))
                                                    .foregroundStyle(BlunrTheme.textSecondary)
                                                    .lineLimit(3)

                                                HStack(spacing: 8) {
                                                    if match.messageCount > 0 {
                                                        HStack(spacing: 6) {
                                                            Image(systemName: "bubble.left.and.bubble.right.fill")
                                                                .font(.system(size: 11, weight: .bold))
                                                            Text(verbatim: "\(match.messageCount)")
                                                                .font(BlunrTheme.bodyFont(12, weight: .semibold))
                                                        }
                                                        .foregroundStyle(BlunrTheme.textMuted)
                                                        .padding(.horizontal, 10)
                                                        .padding(.vertical, 6)
                                                        .background(Capsule().fill(Color.white.opacity(0.06)))
                                                        .overlay(Capsule().stroke(BlunrTheme.border, lineWidth: 1))
                                                    }

                                                    Text(L10n.Matches.openConversation)
                                                        .font(BlunrTheme.bodyFont(13, weight: .semibold))
                                                        .foregroundStyle(BlunrTheme.blush)
                                                    Image(systemName: "arrow.up.right")
                                                        .font(.system(size: 11, weight: .bold))
                                                        .foregroundStyle(BlunrTheme.blush)
                                                }
                                                .padding(.top, 2)
                                            }

                                            Spacer()
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        GlassCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(L10n.Home.matchesTitle)
                                    .font(BlunrTheme.displayFont(26))
                                    .foregroundStyle(BlunrTheme.textPrimary)

                                Text(L10n.Matches.placeholder)
                                    .font(BlunrTheme.bodyFont(15))
                                    .foregroundStyle(BlunrTheme.textSecondary)
                            }
                        }
                    }
                    .padding(24)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func previewText(for match: MatchRecord) -> String {
        let message = match.lastMessageBody?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !message.isEmpty {
            return message
        }
        if let mediaKind = match.lastMessageMediaKind {
            switch mediaKind {
            case .image:
                return L10n.Matches.attachmentImageSent.localized
            case .video:
                return L10n.Matches.attachmentVideoSent.localized
            }
        }
        return L10n.Matches.noMessagesPreview.localized
    }

    private func activityTimestamp(for match: MatchRecord) -> String? {
        let raw = match.lastMessageAt ?? match.createdAt
        guard let date = Self.fractionalTimestampFormatter.date(from: raw)
            ?? Self.standardTimestampFormatter.date(from: raw)
        else { return nil }
        return Self.relativeTimeFormatter.localizedString(for: date, relativeTo: Date())
    }

    private static let fractionalTimestampFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let standardTimestampFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    private static let relativeTimeFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter
    }()
}

#Preview {
    MatchesPlaceholderView()
        .environmentObject(AppState())
}
