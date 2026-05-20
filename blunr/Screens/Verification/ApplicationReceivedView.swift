import SwiftUI

struct ApplicationReceivedView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            BlunrBackground()

            VStack(spacing: 24) {
                Spacer()

                Circle()
                    .fill(BlunrTheme.primaryGradient)
                    .frame(width: 88, height: 88)
                    .overlay(
                        Image(systemName: "checkmark")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundStyle(.white)
                    )

                VStack(spacing: 12) {
                    Text(L10n.Review.receivedTitle)
                        .font(BlunrTheme.displayFont(40))
                        .foregroundStyle(BlunrTheme.textPrimary)

                    Text(L10n.Review.receivedBody)
                        .font(BlunrTheme.bodyFont(17))
                        .foregroundStyle(BlunrTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }

                PrimaryButton(title: L10n.CTA.backToStart) {
                    appState.returnToStart()
                }

                SecondaryButton(title: L10n.CTA.reviewStatus) {
                    appState.goToPendingStatus()
                }

                Spacer()
            }
            .padding(24)
        }
    }
}

#Preview {
    ApplicationReceivedView()
        .environmentObject(AppState())
}
