import SwiftUI

struct EditInstagramHandleView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var handle = ""

    var body: some View {
        ZStack {
            BlunrBackground()

            VStack(alignment: .leading, spacing: 20) {
                Text(L10n.Settings.editInstagramTitle)
                    .font(BlunrTheme.displayFont(34))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(L10n.Settings.editInstagramBody)
                    .font(BlunrTheme.bodyFont(16))
                    .foregroundStyle(BlunrTheme.textSecondary)

                BlunrTextField(
                    title: L10n.Settings.instagramPlaceholder,
                    text: $handle,
                    textInputAutocapitalization: .never
                )

                PrimaryButton(
                    title: L10n.Common.done,
                    isDisabled: handle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                    isLoading: appState.isBusy
                ) {
                    Keyboard.dismiss()
                    Task {
                        await appState.updateInstagramHandle(handle)
                        dismiss()
                    }
                }

                Spacer()
            }
            .padding(24)
        }
        .dismissKeyboardOnBackgroundTap()
        .onAppear {
            handle = appState.profile.instagramHandle
        }
    }
}

#Preview {
    EditInstagramHandleView()
        .environmentObject(AppState())
}
