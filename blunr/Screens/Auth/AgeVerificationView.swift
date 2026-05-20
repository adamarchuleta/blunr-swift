import SwiftUI

struct AgeVerificationView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            BlunrBackground()

            VStack(alignment: .leading, spacing: 24) {
                Spacer()

                Text(L10n.Age.title)
                    .font(BlunrTheme.displayFont(42))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(L10n.Age.subtitle)
                    .font(BlunrTheme.bodyFont(17))
                    .foregroundStyle(BlunrTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                if appState.isAgeBlocked {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(L10n.Age.blockedTitle)
                                .font(BlunrTheme.bodyFont(17, weight: .semibold))
                                .foregroundStyle(BlunrTheme.textPrimary)

                            Text(L10n.Age.blockedBody)
                                .font(BlunrTheme.bodyFont(15))
                                .foregroundStyle(BlunrTheme.textSecondary)
                        }
                    }
                }

                VStack(spacing: 14) {
                    PrimaryButton(title: L10n.Age.confirmAdult) {
                        appState.verifyAge(isAdult: true)
                    }

                    SecondaryButton(title: L10n.Age.confirmMinor) {
                        appState.verifyAge(isAdult: false)
                    }
                }

                Spacer()
            }
            .padding(24)
        }
    }
}

#Preview {
    AgeVerificationView()
        .environmentObject(AppState())
}
