import SwiftUI

struct AppRootView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            currentScreen
                .transition(.opacity.combined(with: .scale(scale: 0.985)))
        }
        .animation(.easeInOut(duration: 0.3), value: appState.route)
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var currentScreen: some View {
        switch appState.route {
        case .landing:
            LandingView()
        case .auth:
            AuthChoiceView()
        case .ageVerification:
            AgeVerificationView()
        case .onboarding:
            OnboardingFlowView()
        case .applicationReceived:
            ApplicationReceivedView()
        case .reviewPending:
            ReviewPendingView()
        case .reviewRejected:
            ReviewRejectedView()
        case .accountSuspended:
            AccountSuspendedView()
        case .home:
            HomeShellView()
        }
    }
}

#Preview {
    AppRootView()
        .environmentObject(AppState())
}
