import SwiftUI

struct ProfileDetailView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    let profile: UserProfile

    @State private var note = ""
    @State private var actionErrorMessage: String?
    @State private var isShowingReportSheet = false
    @State private var isShowingBlockConfirmation = false

    var body: some View {
        ZStack {
            BlunrBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    hero

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top, spacing: 12) {
                            Text("\(profile.firstNameOrFallback), \(profile.age)")
                                .font(BlunrTheme.displayFont(36))
                                .foregroundStyle(BlunrTheme.textPrimary)
                                .lineLimit(2)
                                .minimumScaleFactor(0.72)
                                .fixedSize(horizontal: false, vertical: true)
                                .layoutPriority(1)

                            PremiumBadge(status: profile.subscriptionStatus)
                        }

                        Text(profile.displayLocation)
                            .font(BlunrTheme.bodyFont(15, weight: .medium))
                            .foregroundStyle(BlunrTheme.textMuted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .truncationMode(.tail)

                        Text(profile.bio)
                            .font(BlunrTheme.bodyFont(16))
                            .foregroundStyle(BlunrTheme.textSecondary)
                    }

                    ProfileHighlightsView(profile: profile)

                    GlassCard {
                        VStack(alignment: .leading, spacing: 16) {
                            Text(L10n.Discover.detailTitle)
                                .font(BlunrTheme.displayFont(28))
                                .foregroundStyle(BlunrTheme.textPrimary)

                            Text(L10n.Discover.detailBody)
                                .font(BlunrTheme.bodyFont(15))
                                .foregroundStyle(BlunrTheme.textSecondary)

                            BlunrTextField(
                                title: L10n.Discover.notePlaceholder,
                                text: $note,
                                axis: .vertical,
                                textInputAutocapitalization: .sentences
                            )

                            PrimaryButton(title: L10n.CTA.sendIntent, isLoading: appState.isBusy) {
                                Keyboard.dismiss()
                                Task {
                                    await appState.sendIntent(to: profile, message: note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : note)
                                    dismiss()
                                }
                            }

                            SecondaryButton(title: L10n.CTA.pass, systemImage: "xmark", isDisabled: appState.isBusy) {
                                Task {
                                    await appState.passDiscoveryProfile(profile)
                                    dismiss()
                                }
                            }
                        }
                    }

                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            SecondaryButton(title: L10n.CTA.report, systemImage: "flag") {
                                isShowingReportSheet = true
                            }

                            SecondaryButton(title: L10n.CTA.block, systemImage: "hand.raised") {
                                isShowingBlockConfirmation = true
                            }
                        }
                    }

                    if let actionErrorMessage, !actionErrorMessage.isEmpty {
                        GlassCard(padding: 14) {
                            Text(verbatim: actionErrorMessage)
                                .font(BlunrTheme.bodyFont(14, weight: .medium))
                                .foregroundStyle(BlunrTheme.warning)
                        }
                    }
                }
                .padding(24)
            }
            .interactiveKeyboardDismissal()
        }
        .dismissKeyboardOnBackgroundTap()
        .sheet(isPresented: $isShowingReportSheet) {
            ReportUserSheet(reportedUser: profile, matchID: nil, intentID: nil)
                .environmentObject(appState)
        }
        .confirmationDialog(
            L10n.Moderation.blockTitle.localized,
            isPresented: $isShowingBlockConfirmation,
            titleVisibility: .visible
        ) {
            Button(L10n.CTA.block.localized, role: .destructive) {
                Task {
                    await blockProfile()
                }
            }
            Button(L10n.Common.cancel.localized, role: .cancel) {}
        } message: {
            Text(L10n.Moderation.blockBody)
        }
    }

    private var hero: some View {
        ZStack(alignment: .bottomLeading) {
            TabView {
                if profile.photoItems.isEmpty {
                    PhotoPickerTile(photo: nil, height: 452)
                } else {
                    ForEach(profile.photoItems) { photo in
                        PhotoPickerTile(photo: photo, height: 452)
                    }
                }
            }
            .frame(height: 452)
            .tabViewStyle(.page(indexDisplayMode: .automatic))

            LinearGradient(
                colors: [
                    Color.black.opacity(0),
                    Color.black.opacity(0.1),
                    Color.black.opacity(0.48),
                    Color.black.opacity(0.76)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .allowsHitTesting(false)

            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 12) {
                    Text("\(profile.firstNameOrFallback), \(profile.age)")
                        .font(BlunrTheme.displayFont(34))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.72)
                        .fixedSize(horizontal: false, vertical: true)
                        .layoutPriority(1)

                    PremiumBadge(status: profile.subscriptionStatus)
                }

                Text(profile.displayLocation)
                    .font(BlunrTheme.bodyFont(14, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.84))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .truncationMode(.tail)

                Text(profile.bio)
                    .font(BlunrTheme.bodyFont(15))
                    .foregroundStyle(Color.white.opacity(0.94))
                    .lineLimit(3)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 20)
            .padding(.top, 40)
        }
    }

    private func blockProfile() async {
        do {
            try await appState.blockUser(profile)
            dismiss()
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }
}
