import SwiftUI

struct VisibilityToggleView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            BlunrBackground()

            VStack(alignment: .leading, spacing: 20) {
                Text(L10n.Settings.visibilityTitle)
                    .font(BlunrTheme.displayFont(34))
                    .foregroundStyle(BlunrTheme.textPrimary)

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Toggle(isOn: Binding(get: {
                            appState.profile.isVisible
                        }, set: { newValue in
                            Task {
                                await appState.updateVisibility(newValue)
                            }
                        })) {
                            Text(L10n.visibleInApp)
                                .font(BlunrTheme.bodyFont(17, weight: .semibold))
                                .foregroundStyle(BlunrTheme.textPrimary)
                        }
                        .tint(BlunrTheme.rubyBright)

                        Text(L10n.Settings.visibilityBody)
                            .font(BlunrTheme.bodyFont(15))
                            .foregroundStyle(BlunrTheme.textSecondary)
                    }
                }

                Spacer()
            }
            .padding(24)
        }
    }
}

#Preview {
    VisibilityToggleView()
        .environmentObject(AppState())
}
