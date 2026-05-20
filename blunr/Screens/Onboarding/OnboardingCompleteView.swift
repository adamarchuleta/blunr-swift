import SwiftUI

struct OnboardingCompleteView: View {
    @EnvironmentObject private var appState: AppState
    let action: () -> Void

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 18) {
                Text(L10n.Onboarding.completeTitle)
                    .font(BlunrTheme.displayFont(34))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(L10n.Onboarding.completeBody)
                    .font(BlunrTheme.bodyFont(16))
                    .foregroundStyle(BlunrTheme.textSecondary)

                PrimaryButton(title: L10n.Onboarding.completeCTA, isLoading: appState.isBusy) {
                    action()
                }
            }
        }
    }
}

#Preview {
    ZStack {
        BlunrBackground()
        OnboardingCompleteView {}
            .environmentObject(AppState())
            .padding()
    }
}
