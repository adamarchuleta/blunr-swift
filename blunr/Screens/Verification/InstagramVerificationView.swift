import SwiftUI

struct InstagramVerificationView: View {
    @EnvironmentObject private var appState: AppState
    @State private var handle = ""
    @State private var errorKey: L10nKey?

    var body: some View {
        ZStack {
            BlunrBackground()

            VStack(alignment: .leading, spacing: 22) {
                Spacer()

                Text(L10n.Instagram.title)
                    .font(BlunrTheme.displayFont(40))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(L10n.Instagram.subtitle)
                    .font(BlunrTheme.bodyFont(17))
                    .foregroundStyle(BlunrTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                GlassCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(L10n.Instagram.helper)
                            .font(BlunrTheme.bodyFont(14))
                            .foregroundStyle(BlunrTheme.textSecondary)

                        BlunrTextField(
                            title: L10n.Instagram.placeholder,
                            text: $handle,
                            textInputAutocapitalization: .never
                        )

                        if let errorKey {
                            Text(errorKey)
                                .font(BlunrTheme.bodyFont(13, weight: .medium))
                                .foregroundStyle(BlunrTheme.rubyBright)
                        }
                    }
                }

                PrimaryButton(title: L10n.CTA.submit, isLoading: appState.isBusy) {
                    Keyboard.dismiss()
                    Task {
                        await submit()
                    }
                }

                SecondaryButton(title: L10n.CTA.skipInstagram) {
                    Task {
                        handle = demoHandle
                        await appState.submitInstagram(handle: demoHandle)
                    }
                }

                Spacer()
            }
            .padding(24)
        }
        .dismissKeyboardOnBackgroundTap()
    }

    private func submit() async {
        let trimmed = handle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            errorKey = L10n.Instagram.errorEmpty
            Haptics.warning()
            return
        }

        errorKey = nil
        await appState.submitInstagram(handle: trimmed)
    }

    private var demoHandle: String {
        if !appState.profile.displayName.isEmpty {
            return "@\(appState.profile.displayName.lowercased()).blunr"
        }
        return "@blunr.demo"
    }
}

#Preview {
    InstagramVerificationView()
        .environmentObject(AppState())
}
