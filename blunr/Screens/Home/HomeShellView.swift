import SwiftUI

struct HomeShellView: View {
    @Environment(\.scenePhase) private var scenePhase
    @EnvironmentObject private var appState: AppState

    var body: some View {
        TabView(selection: $appState.selectedHomeTab) {
            if appState.shouldShowInbox {
                InboxView()
                    .tabItem {
                        Label {
                            Text(L10n.Tabs.inbox)
                        } icon: {
                            Image(systemName: "tray.full")
                        }
                    }
                    .tag(HomeTab.inbox)
                    .badge(appState.unreadInboxCount)
            } else {
                MaleDiscoverView()
                    .tabItem {
                        Label {
                            Text(L10n.Tabs.discover)
                        } icon: {
                            Image(systemName: "sparkles")
                        }
                    }
                    .tag(HomeTab.discover)

                ExploreView()
                    .tabItem {
                        Label {
                            Text(L10n.Tabs.explore)
                        } icon: {
                            Image(systemName: "square.grid.2x2")
                        }
                    }
                    .tag(HomeTab.explore)
            }

            MatchesPlaceholderView()
                .tabItem {
                    Label {
                        Text(L10n.Tabs.matches)
                    } icon: {
                        Image(systemName: "person.2")
                    }
                }
                .tag(HomeTab.matches)
                .badge(appState.unreadMatchesCount)

            ProfilePreviewView()
                .tabItem {
                    Label {
                        Text(L10n.Tabs.profile)
                    } icon: {
                        Image(systemName: "person.crop.rectangle")
                    }
                }
                .tag(HomeTab.profile)

            PremiumView()
                .tabItem {
                    Label {
                        Text(L10n.Tabs.premium)
                    } icon: {
                        Image(systemName: "crown")
                    }
                }
                .tag(HomeTab.premium)
        }
        .tint(BlunrTheme.blush)
        .overlay(alignment: .top) {
            if let notice = appState.deliveryNotice {
                DeliveryNoticeBanner(notice: notice)
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .task {
            await appState.refreshHomeData()
            appState.markCurrentHomeTabSeen()
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(20))
                await appState.refreshHomeData()
            }
        }
        .onChange(of: appState.selectedHomeTab) {
            appState.markCurrentHomeTabSeen()
            Task {
                await appState.refreshHomeData()
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else { return }
            Task {
                await appState.refreshHomeData()
            }
        }
    }
}

#Preview {
    HomeShellView()
        .environmentObject(AppState())
}
