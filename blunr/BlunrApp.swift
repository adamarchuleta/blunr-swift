import SwiftUI
import GoogleSignIn

@main
struct BlunrApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .id(appState.appLanguage.rawValue)
                .environmentObject(appState)
                .environmentObject(appState.subscriptionManager)
                .environment(\.locale, appState.locale)
                .onOpenURL { url in
                    GIDSignIn.sharedInstance.handle(url)
                }
        }
    }
}
