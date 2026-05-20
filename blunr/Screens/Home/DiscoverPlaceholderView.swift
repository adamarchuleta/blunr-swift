import SwiftUI

struct DiscoverPlaceholderView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack {
            ZStack {
                BlunrBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        TopBar(title: L10n.appName) {
                            StatusBadge(status: appState.profile.reviewStatus)
                        }

                        GlassCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(L10n.Home.premiumTitle)
                                    .font(BlunrTheme.displayFont(28))
                                    .foregroundStyle(BlunrTheme.textPrimary)

                                Text(L10n.Home.premiumBody)
                                    .font(BlunrTheme.bodyFont(16))
                                    .foregroundStyle(BlunrTheme.textSecondary)

                                SecondaryButton(title: L10n.CTA.viewPremium) {}
                            }
                        }

                        EmptyStateView(
                            title: L10n.Home.discoverTitle,
                            bodyText: L10n.Home.discoverBody,
                            systemImage: "sparkles.rectangle.stack.fill"
                        )
                    }
                    .padding(24)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

#Preview {
    DiscoverPlaceholderView()
        .environmentObject(AppState())
}
