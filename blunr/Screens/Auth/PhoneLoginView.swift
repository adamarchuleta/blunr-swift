import SwiftUI

struct PhoneLoginView: View {
    @EnvironmentObject private var appState: AppState
    @State private var phoneNumber = ""

    var body: some View {
        ZStack {
            BlunrBackground()

            VStack(alignment: .leading, spacing: 24) {
                Spacer()

                Text(L10n.Phone.title)
                    .font(BlunrTheme.displayFont(38))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(L10n.Phone.subtitle)
                    .font(BlunrTheme.bodyFont(16))
                    .foregroundStyle(BlunrTheme.textSecondary)

                BlunrTextField(
                    title: L10n.Phone.placeholder,
                    text: $phoneNumber,
                    keyboardType: .phonePad,
                    textInputAutocapitalization: .never
                )

                if let error = appState.authErrorMessage {
                    Text(verbatim: error)
                        .font(BlunrTheme.bodyFont(13, weight: .medium))
                        .foregroundStyle(BlunrTheme.warning)
                }

                PrimaryButton(
                    title: L10n.Phone.cta,
                    isDisabled: phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines).count < 7,
                    isLoading: appState.isBusy
                ) {
                    Keyboard.dismiss()
                    Task {
                        await appState.authenticate(using: .phone, identifier: phoneNumber)
                    }
                }

                Spacer()
            }
            .padding(24)
        }
        .dismissKeyboardOnBackgroundTap()
    }
}

#Preview {
    PhoneLoginView()
        .environmentObject(AppState())
}
