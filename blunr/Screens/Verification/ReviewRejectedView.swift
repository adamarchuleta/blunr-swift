import SwiftUI

struct ReviewRejectedView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            BlunrBackground()

            VStack(alignment: .leading, spacing: 24) {
                Spacer()

                Text(L10n.Review.rejectedTitle)
                    .font(BlunrTheme.displayFont(42))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(L10n.Review.rejectedBody)
                    .font(BlunrTheme.bodyFont(17))
                    .foregroundStyle(BlunrTheme.textSecondary)

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        StatusBadge(status: .rejected)

                        if let note = trimmedReviewNote, !note.isEmpty {
                            Text(L10n.Review.rejectedNoteTitle)
                                .font(BlunrTheme.bodyFont(13, weight: .semibold))
                                .foregroundStyle(BlunrTheme.textMuted)

                            Text(verbatim: note)
                                .font(BlunrTheme.bodyFont(15))
                                .foregroundStyle(BlunrTheme.textPrimary)
                        } else {
                            Text(L10n.Review.rejectedFallbackNote)
                                .font(BlunrTheme.bodyFont(15))
                                .foregroundStyle(BlunrTheme.textSecondary)
                        }
                    }
                }

                VStack(spacing: 14) {
                    PrimaryButton(title: L10n.Review.rejectedCTA) {
                        appState.startResubmission()
                    }

                    SecondaryButton(title: L10n.Review.refreshCTA, isDisabled: appState.isBusy) {
                        Task {
                            await appState.refreshProfileStatus()
                        }
                    }

                    SecondaryButton(title: L10n.CTA.logout) {
                        appState.logout()
                    }
                }

                Spacer()
            }
            .padding(24)
        }
    }

    private var trimmedReviewNote: String? {
        appState.profile.reviewNote?.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

#Preview {
    ReviewRejectedView()
        .environmentObject(AppState())
}
