import SwiftUI

struct AccountSuspendedView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            BlunrBackground()

            VStack(alignment: .leading, spacing: 24) {
                Spacer()

                Text(L10n.Account.suspendedTitle)
                    .font(BlunrTheme.displayFont(42))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(L10n.Account.suspendedBody)
                    .font(BlunrTheme.bodyFont(17))
                    .foregroundStyle(BlunrTheme.textSecondary)

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        StatusBadge(status: .underReview)

                        if let note = trimmedSuspensionNote, !note.isEmpty {
                            Text(L10n.Account.suspendedNoteTitle)
                                .font(BlunrTheme.bodyFont(13, weight: .semibold))
                                .foregroundStyle(BlunrTheme.textMuted)

                            Text(verbatim: note)
                                .font(BlunrTheme.bodyFont(15))
                                .foregroundStyle(BlunrTheme.textPrimary)
                        } else {
                            Text(L10n.Account.suspendedFallbackNote)
                                .font(BlunrTheme.bodyFont(15))
                                .foregroundStyle(BlunrTheme.textSecondary)
                        }
                    }
                }

                VStack(spacing: 14) {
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

    private var trimmedSuspensionNote: String? {
        appState.profile.accountStatusNote?.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

#Preview {
    AccountSuspendedView()
        .environmentObject(AppState())
}
