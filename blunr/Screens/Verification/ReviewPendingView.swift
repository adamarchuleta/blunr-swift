import SwiftUI

struct ReviewPendingView: View {
    @Environment(\.scenePhase) private var scenePhase
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            BlunrBackground()

            VStack(alignment: .leading, spacing: 24) {
                Spacer()

                Text(L10n.Review.pendingTitle)
                    .font(BlunrTheme.displayFont(42))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(L10n.Review.pendingBody)
                    .font(BlunrTheme.bodyFont(17))
                    .foregroundStyle(BlunrTheme.textSecondary)

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        StatusBadge(status: .underReview)
                        Text(L10n.Review.calmNote)
                            .font(BlunrTheme.bodyFont(15))
                            .foregroundStyle(BlunrTheme.textSecondary)
                    }
                }

                VStack(spacing: 14) {
                    PrimaryButton(title: L10n.Review.refreshCTA, isLoading: appState.isBusy) {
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
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(25))
                guard appState.route == .reviewPending else { break }
                await appState.refreshProfileStatus()
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else { return }
            Task {
                await appState.refreshProfileStatus()
            }
        }
    }
}

#Preview {
    ReviewPendingView()
        .environmentObject(AppState())
}
