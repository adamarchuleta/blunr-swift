import SwiftUI

struct InboxView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack {
            ZStack {
                BlunrBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        TopBar(title: L10n.Inbox.title) {
                            Text("\(appState.inboxItems.count)")
                                .font(BlunrTheme.bodyFont(14, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(BlunrTheme.primaryGradient))
                        }

                        Text(L10n.Inbox.subtitle)
                            .font(BlunrTheme.bodyFont(16))
                            .foregroundStyle(BlunrTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)

                        if appState.inboxItems.isEmpty {
                            EmptyStateView(
                                title: L10n.Inbox.emptyTitle,
                                bodyText: L10n.Inbox.emptyBody,
                                systemImage: "tray"
                            )
                        } else {
                            ForEach(appState.inboxItems) { intent in
                                NavigationLink {
                                    IntentDetailView(intent: intent)
                                } label: {
                                    IntentCardView(intent: intent)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(24)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

#Preview {
    InboxView()
        .environmentObject(AppState())
}
