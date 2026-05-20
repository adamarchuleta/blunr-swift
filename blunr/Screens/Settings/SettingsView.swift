import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @State private var isShowingDeleteConfirmation = false
    @State private var deletionErrorMessage: String?

    var body: some View {
        NavigationStack {
            ZStack {
                BlunrBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        Text(L10n.Settings.title)
                            .font(BlunrTheme.displayFont(36))
                            .foregroundStyle(BlunrTheme.textPrimary)

                        NavigationLink {
                            EditProfileDetailsView()
                        } label: {
                            settingsCard(
                                title: L10n.Settings.profileDetailsTitle,
                                trailing: AnyView(Image(systemName: "chevron.right").foregroundStyle(BlunrTheme.textMuted))
                            ) {
                                Text(L10n.Settings.profileDetailsBody)
                            }
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            EditPhotosView()
                        } label: {
                            settingsCard(
                                title: L10n.Settings.photosTitle,
                                trailing: AnyView(Image(systemName: "chevron.right").foregroundStyle(BlunrTheme.textMuted))
                            ) {
                                Text(L10n.Settings.photosBody)
                            }
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            VisibilityToggleView()
                        } label: {
                            settingsCard(
                                title: L10n.Settings.visibilityTitle,
                                trailing: AnyView(Toggle("", isOn: Binding(get: {
                                    appState.profile.isVisible
                                }, set: { newValue in
                                    Task {
                                        await appState.updateVisibility(newValue)
                                    }
                                }))
                                .labelsHidden()
                                .tint(BlunrTheme.rubyBright))
                            ) {
                                Text(L10n.Settings.visibilityBody)
                            }
                        }
                        .buttonStyle(.plain)

                        GlassCard {
                            VStack(alignment: .leading, spacing: 14) {
                                Text(L10n.Settings.languageTitle)
                                    .font(BlunrTheme.bodyFont(17, weight: .semibold))
                                    .foregroundStyle(BlunrTheme.textPrimary)

                                Text(L10n.Settings.languageBody)
                                    .font(BlunrTheme.bodyFont(15))
                                    .foregroundStyle(BlunrTheme.textSecondary)

                                LanguageToggle()
                            }
                        }

                        NavigationLink {
                            EditInstagramHandleView()
                        } label: {
                            settingsCard(
                                title: L10n.Settings.instagramTitle,
                                trailing: AnyView(Image(systemName: "chevron.right").foregroundStyle(BlunrTheme.textMuted))
                            ) {
                                if appState.profile.instagramHandle.isEmpty {
                                    Text(L10n.Settings.instagramPlaceholder)
                                } else {
                                    Text(verbatim: appState.profile.instagramHandle)
                                }
                            }
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            PremiumView()
                        } label: {
                            settingsCard(
                                title: L10n.Settings.premiumTitle,
                                trailing: AnyView(Image(systemName: "chevron.right").foregroundStyle(BlunrTheme.textMuted))
                            ) {
                                VStack(alignment: .leading, spacing: 10) {
                                    Text(L10n.Settings.premiumBody)

                                    Text(appState.effectiveSubscriptionStatus.labelKey)
                                        .font(BlunrTheme.bodyFont(14, weight: .semibold))
                                        .foregroundStyle(BlunrTheme.blush)
                                }
                            }
                        }
                        .buttonStyle(.plain)

                        Button {
                            isShowingDeleteConfirmation = true
                        } label: {
                            GlassCard {
                                HStack(spacing: 16) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text(L10n.Settings.deleteAccountTitle)
                                            .font(BlunrTheme.bodyFont(17, weight: .semibold))
                                            .foregroundStyle(BlunrTheme.rubyBright)

                                        Text(L10n.Settings.deleteAccountBody)
                                            .font(BlunrTheme.bodyFont(15))
                                            .foregroundStyle(BlunrTheme.textSecondary)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }

                                    Spacer()

                                    Image(systemName: "trash")
                                        .foregroundStyle(BlunrTheme.rubyBright)
                                }
                            }
                        }
                        .buttonStyle(.plain)

                        SecondaryButton(title: L10n.CTA.logout) {
                            appState.logout()
                        }
                    }
                    .padding(24)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog(
                L10n.Settings.deleteAccountTitle.localized,
                isPresented: $isShowingDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button(L10n.Settings.deleteAccountTitle.localized, role: .destructive) {
                    Task {
                        let didDelete = await appState.deleteAccount()
                        if !didDelete {
                            deletionErrorMessage = appState.authErrorMessage ?? "We couldn't delete your account right now."
                        }
                    }
                }
                Button(L10n.Common.cancel.localized, role: .cancel) {}
            } message: {
                Text(L10n.Settings.deleteAccountConfirmation)
            }
            .alert(
                L10n.Settings.deleteAccountTitle.localized,
                isPresented: Binding(
                    get: { deletionErrorMessage != nil },
                    set: { newValue in
                        if !newValue {
                            deletionErrorMessage = nil
                        }
                    }
                )
            ) {
                Button(L10n.Common.done.localized, role: .cancel) {}
            } message: {
                Text(verbatim: deletionErrorMessage ?? "")
            }
        }
    }

    private func settingsCard<Body: View>(
        title: L10nKey,
        trailing: AnyView,
        @ViewBuilder body: () -> Body
    ) -> some View {
        GlassCard {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(title)
                        .font(BlunrTheme.bodyFont(17, weight: .semibold))
                        .foregroundStyle(BlunrTheme.textPrimary)

                    body()
                        .font(BlunrTheme.bodyFont(15))
                        .foregroundStyle(BlunrTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                trailing
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppState())
}
