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

                        HStack(alignment: .top, spacing: 10) {
                            Text("\(intent.senderProfile?.firstNameOrFallback ?? "Member"), \(intent.senderProfile?.age ?? 0)")
                                .font(BlunrTheme.bodyFont(18, weight: .semibold))
                                .foregroundStyle(BlunrTheme.textPrimary)
                                .lineLimit(2)
                                .minimumScaleFactor(0.8)
                                .fixedSize(horizontal: false, vertical: true)
                                .layoutPriority(1)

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
        ZStack(alignment: .bottomLeading) {
            TabView {
                let photos = intent.senderProfile?.photoItems ?? []
                if photos.isEmpty {
                    PhotoPickerTile(photo: nil, height: 452)
                } else {
                    ForEach(photos) { photo in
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
                    Text("\(intent.senderProfile?.firstNameOrFallback ?? "Member"), \(intent.senderProfile?.age ?? 0)")
                        .font(BlunrTheme.displayFont(34))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.72)
                        .fixedSize(horizontal: false, vertical: true)
                        .layoutPriority(1)

                    if let senderProfile = intent.senderProfile {
                        PremiumBadge(status: senderProfile.subscriptionStatus)
                    }
                }

                Text(intent.senderProfile?.displayLocation ?? "")
                    .font(BlunrTheme.bodyFont(14, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.84))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .truncationMode(.tail)

                Text(intent.senderProfile?.bio ?? "")
                    .font(BlunrTheme.bodyFont(15))
                    .foregroundStyle(Color.white.opacity(0.94))
                    .lineLimit(3)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 20)
            .padding(.top, 40)
        }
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
