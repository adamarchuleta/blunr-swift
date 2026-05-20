import SwiftUI

struct IntentDetailView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    let intent: IntentSignal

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
                        Text(L10n.Inbox.detailTitle)
                            .font(BlunrTheme.displayFont(34))
                            .foregroundStyle(BlunrTheme.textPrimary)

                        HStack(alignment: .center, spacing: 10) {
                            Text("\(intent.senderProfile?.firstNameOrFallback ?? "Member"), \(intent.senderProfile?.age ?? 0)")
                                .font(BlunrTheme.bodyFont(18, weight: .semibold))
                                .foregroundStyle(BlunrTheme.textPrimary)

                            if let senderProfile = intent.senderProfile {
                                PremiumBadge(status: senderProfile.subscriptionStatus)
                            }
                        }

                        Text(intent.senderProfile?.bio ?? "")
                            .font(BlunrTheme.bodyFont(16))
                            .foregroundStyle(BlunrTheme.textSecondary)
                    }

                    if let message = intent.message, !message.isEmpty {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(L10n.Inbox.noteTitle)
                                    .font(BlunrTheme.bodyFont(16, weight: .semibold))
                                    .foregroundStyle(BlunrTheme.textPrimary)

                                Text(verbatim: message)
                                    .font(BlunrTheme.bodyFont(15))
                                    .foregroundStyle(BlunrTheme.textSecondary)
                            }
                        }
                    }

                    GlassCard {
                        VStack(spacing: 12) {
                            PrimaryButton(title: L10n.CTA.accept, isLoading: appState.isBusy) {
                                Task {
                                    await appState.respond(to: intent, action: .accept)
                                    dismiss()
                                }
                            }

                            SecondaryButton(title: L10n.CTA.shortlist) {
                                Task {
                                    await appState.respond(to: intent, action: .shortlist)
                                    dismiss()
                                }
                            }

                            SecondaryButton(title: L10n.CTA.pass) {
                                Task {
                                    await appState.respond(to: intent, action: .pass)
                                    dismiss()
                                }
                            }
                        }
                    }

                    GlassCard {
                        VStack(spacing: 12) {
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

                    Text(L10n.Inbox.shortlistBody)
                        .font(BlunrTheme.bodyFont(13))
                        .foregroundStyle(BlunrTheme.textMuted)
                }
                .padding(24)
            }
        }
        .sheet(isPresented: $isShowingReportSheet) {
            if let sender = intent.senderProfile {
                ReportUserSheet(reportedUser: sender, matchID: nil, intentID: intent.id)
                    .environmentObject(appState)
            }
        }
        .confirmationDialog(
            L10n.Moderation.blockTitle.localized,
            isPresented: $isShowingBlockConfirmation,
            titleVisibility: .visible
        ) {
            Button(L10n.CTA.block.localized, role: .destructive) {
                Task {
                    await blockSender()
                }
            }
            Button(L10n.Common.cancel.localized, role: .cancel) {}
        } message: {
            Text(L10n.Moderation.blockBody)
        }
    }

    private var hero: some View {
        TabView {
            let photos = intent.senderProfile?.photoItems ?? []
            if photos.isEmpty {
                PhotoPickerTile(photo: nil) {}
                    .frame(height: 360)
            } else {
                ForEach(photos) { photo in
                    PhotoPickerTile(photo: photo) {}
                        .frame(height: 360)
                }
            }
        }
        .frame(height: 360)
        .tabViewStyle(.page(indexDisplayMode: .automatic))
    }

    private func blockSender() async {
        guard let sender = intent.senderProfile else { return }
        do {
            try await appState.blockUser(sender, intentID: intent.id)
            dismiss()
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }
}
