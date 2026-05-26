import SwiftUI

struct EmailLoginView: View {
    private enum Mode {
        case signIn
        case signUp
    }

    @EnvironmentObject private var appState: AppState
    @State private var email = ""
    @State private var password = ""
    @State private var mode: Mode = .signIn

    var body: some View {
        ZStack {
            BlunrBackground()

            VStack(alignment: .leading, spacing: 24) {
                Spacer()

                Text(L10n.Email.title)
                    .font(BlunrTheme.displayFont(38))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(L10n.Email.subtitle)
                    .font(BlunrTheme.bodyFont(16))
                    .foregroundStyle(BlunrTheme.textSecondary)

                HStack(spacing: 10) {
                    OptionChip(title: L10n.CTA.login, isSelected: mode == .signIn) {
                        mode = .signIn
                        appState.authErrorMessage = nil
                        appState.authInfoMessage = nil
                    }

                    OptionChip(title: L10n.CTA.signUp, isSelected: mode == .signUp) {
                        mode = .signUp
                        appState.authErrorMessage = nil
                        appState.authInfoMessage = nil
                    }
                }

                BlunrTextField(
                    title: L10n.Email.placeholder,
                    text: $email,
                    keyboardType: .emailAddress,
                    textInputAutocapitalization: .never,
                    textContentType: .emailAddress
                )

                BlunrTextField(
                    title: L10n.Email.passwordPlaceholder,
                    text: $password,
                    isSecure: true,
                    keyboardType: .default,
                    textInputAutocapitalization: .never,
                    textContentType: mode == .signIn ? .password : .newPassword
                )

                if let error = appState.authErrorMessage {
                    Text(verbatim: error)
                        .font(BlunrTheme.bodyFont(13, weight: .medium))
                        .foregroundStyle(BlunrTheme.warning)
                }

                if let info = appState.authInfoMessage {
                    Text(verbatim: info)
                        .font(BlunrTheme.bodyFont(13, weight: .medium))
                        .foregroundStyle(BlunrTheme.blush)
                }

                PrimaryButton(
                    title: mode == .signIn ? L10n.CTA.login : L10n.CTA.signUp,
                    isDisabled: !canSubmit,
                    isLoading: appState.isBusy
                ) {
                    Keyboard.dismiss()
                    Task {
                        await appState.authenticateWithEmail(
                            email: email,
                            password: password,
                            mode: mode == .signIn ? .signIn : .signUp
                        )
                    }
                }

                Spacer()
            }
            .padding(24)
        }
        .dismissKeyboardOnBackgroundTap()
    }

    private var canSubmit: Bool {
        email.trimmingCharacters(in: .whitespacesAndNewlines).contains("@")
            && password.trimmingCharacters(in: .whitespacesAndNewlines).count >= 8
    }
}

#Preview {
    EmailLoginView()
        .environmentObject(AppState())
}
