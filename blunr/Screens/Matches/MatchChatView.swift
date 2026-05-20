import SwiftUI

struct MatchChatView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState

    let match: MatchRecord

    @State private var messages: [ChatMessage] = []
    @State private var draft = ""
    @State private var isLoading = false
    @State private var isSending = false
    @State private var errorMessage: String?
    @FocusState private var isComposerFocused: Bool
    @State private var isShowingActions = false
    @State private var isShowingReportSheet = false
    @State private var isShowingBlockConfirmation = false
    @State private var isShowingUnmatchConfirmation = false

    private let chatService = NetworkChatService()

    var body: some View {
        ZStack {
            BlunrBackground()
                .contentShape(Rectangle())
                .onTapGesture {
                    dismissKeyboard()
                }

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        TopBar(title: L10n.Matches.conversationTitle) {
                            HStack(spacing: 10) {
                                if let location = match.otherProfile?.displayLocation, !location.isEmpty {
                                    Text(verbatim: location)
                                        .font(BlunrTheme.bodyFont(13, weight: .semibold))
                                        .foregroundStyle(BlunrTheme.textMuted)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            Capsule()
                                                .fill(Color.white.opacity(0.06))
                                        )
                                        .overlay(
                                            Capsule()
                                                .stroke(BlunrTheme.border, lineWidth: 1)
                                        )
                                }

                                Button {
                                    isShowingActions = true
                                } label: {
                                    Image(systemName: "ellipsis")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundStyle(BlunrTheme.textPrimary)
                                        .padding(12)
                                        .background(Circle().fill(Color.white.opacity(0.06)))
                                        .overlay(Circle().stroke(BlunrTheme.border, lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        matchHeader

                        if let errorMessage, !errorMessage.isEmpty {
                            GlassCard(padding: 14) {
                                Text(verbatim: errorMessage)
                                    .font(BlunrTheme.bodyFont(14, weight: .medium))
                                    .foregroundStyle(BlunrTheme.warning)
                            }
                        }

                        if isLoading && messages.isEmpty {
                            GlassCard {
                                HStack(spacing: 12) {
                                    ProgressView()
                                        .tint(BlunrTheme.blush)
                                    Text(L10n.Matches.subtitle)
                                        .font(BlunrTheme.bodyFont(15))
                                        .foregroundStyle(BlunrTheme.textSecondary)
                                }
                            }
                        } else if messages.isEmpty {
                            EmptyStateView(
                                title: L10n.Matches.conversationEmptyTitle,
                                bodyText: L10n.Matches.conversationEmptyBody,
                                systemImage: "bubble.left.and.bubble.right.fill"
                            )
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(messages) { message in
                                    messageRow(for: message)
                                        .id(message.id)
                                }
                            }
                        }
                    }
                    .padding(24)
                    .padding(.bottom, 12)
                }
                .scrollDismissesKeyboard(.interactively)
                .simultaneousGesture(
                    TapGesture().onEnded {
                        dismissKeyboard()
                    }
                )
                .refreshable {
                    await loadMessages(showLoading: false)
                }
                .safeAreaInset(edge: .bottom) {
                    composer
                }
                .task(id: match.id) {
                    await loadMessages(showLoading: true)
                    appState.markMatchSeen(
                        matchID: match.id,
                        activityAt: messages.last?.createdAt ?? match.lastMessageAt ?? match.createdAt
                    )
                    scrollToBottom(proxy, animated: false)
                    while !Task.isCancelled {
                        try? await Task.sleep(for: .seconds(12))
                        await loadMessages(showLoading: false)
                    }
                }
                .onChange(of: messages.count) {
                    appState.markMatchSeen(
                        matchID: match.id,
                        activityAt: messages.last?.createdAt ?? match.lastMessageAt ?? match.createdAt
                    )
                    scrollToBottom(proxy, animated: true)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $isShowingReportSheet) {
            if let otherProfile = match.otherProfile {
                ReportUserSheet(reportedUser: otherProfile, matchID: match.id, intentID: nil)
                    .environmentObject(appState)
            }
        }
        .confirmationDialog(
            L10n.Matches.actionsTitle.localized,
            isPresented: $isShowingActions,
            titleVisibility: .visible
        ) {
            Button(L10n.CTA.report.localized) {
                isShowingReportSheet = true
            }
            Button(L10n.CTA.unmatch.localized, role: .destructive) {
                isShowingUnmatchConfirmation = true
            }
            Button(L10n.CTA.block.localized, role: .destructive) {
                isShowingBlockConfirmation = true
            }
            Button(L10n.Common.cancel.localized, role: .cancel) {}
        }
        .confirmationDialog(
            L10n.Moderation.unmatchTitle.localized,
            isPresented: $isShowingUnmatchConfirmation,
            titleVisibility: .visible
        ) {
            Button(L10n.CTA.unmatch.localized, role: .destructive) {
                Task {
                    await unmatch()
                }
            }
            Button(L10n.Common.cancel.localized, role: .cancel) {}
        } message: {
            Text(L10n.Moderation.unmatchBody)
        }
        .confirmationDialog(
            L10n.Moderation.blockTitle.localized,
            isPresented: $isShowingBlockConfirmation,
            titleVisibility: .visible
        ) {
            Button(L10n.CTA.block.localized, role: .destructive) {
                Task {
                    await blockMatch()
                }
            }
            Button(L10n.Common.cancel.localized, role: .cancel) {}
        } message: {
            Text(L10n.Moderation.blockBody)
        }
    }

    private var matchHeader: some View {
        GlassCard {
            HStack(spacing: 16) {
                PhotoPickerTile(photo: match.otherProfile?.firstPhoto) {}
                    .frame(width: 112, height: 132)

                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .center, spacing: 10) {
                        Text("\(match.otherProfile?.firstNameOrFallback ?? "Member"), \(match.otherProfile?.age ?? 0)")
                            .font(BlunrTheme.displayFont(28))
                            .foregroundStyle(BlunrTheme.textPrimary)

                        if let otherProfile = match.otherProfile {
                            PremiumBadge(status: otherProfile.subscriptionStatus)
                        }
                    }

                    Text(match.otherProfile?.displayLocation ?? "")
                        .font(BlunrTheme.bodyFont(14, weight: .medium))
                        .foregroundStyle(BlunrTheme.textMuted)

                    Text(match.otherProfile?.bio ?? "")
                        .font(BlunrTheme.bodyFont(14))
                        .foregroundStyle(BlunrTheme.textSecondary)
                        .lineLimit(3)
                }

                Spacer(minLength: 0)
            }
        }
    }

    private var composer: some View {
        HStack(alignment: .bottom, spacing: 10) {
            TextField(
                L10n.Matches.composerPlaceholder.localized,
                text: $draft,
                axis: .vertical
            )
            .font(BlunrTheme.bodyFont(16))
            .foregroundStyle(BlunrTheme.textPrimary)
            .textInputAutocapitalization(.sentences)
            .focused($isComposerFocused)
            .lineLimit(1...4)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(BlunrTheme.border, lineWidth: 1)
            )

            Button {
                Task {
                    await sendMessage()
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(canSend ? AnyShapeStyle(BlunrTheme.primaryGradient) : AnyShapeStyle(Color.white.opacity(0.08)))
                        .frame(width: 46, height: 46)

                    if isSending {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(canSend ? Color.white : BlunrTheme.textMuted)
                    }
                }
            }
            .buttonStyle(.plain)
            .disabled(!canSend || isSending)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(
            Rectangle()
                .fill(Color(red: 0.13, green: 0.08, blue: 0.11).opacity(0.96))
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(alignment: .top) {
            Rectangle()
                .fill(BlunrTheme.border)
                .frame(height: 1)
        }
    }

    private var canSend: Bool {
        !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func messageRow(for message: ChatMessage) -> some View {
        let isMine = message.isFrom(userID: appState.profile.id)

        return HStack {
            if isMine { Spacer(minLength: 56) }

            VStack(alignment: isMine ? .trailing : .leading, spacing: 6) {
                Text(verbatim: message.body)
                    .font(BlunrTheme.bodyFont(15))
                    .foregroundStyle(isMine ? Color.white : BlunrTheme.textPrimary)
                    .multilineTextAlignment(isMine ? .trailing : .leading)

                Text(verbatim: formattedTimestamp(message.createdAt))
                    .font(BlunrTheme.bodyFont(12, weight: .medium))
                    .foregroundStyle(isMine ? Color.white.opacity(0.72) : BlunrTheme.textMuted)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(isMine ? AnyShapeStyle(BlunrTheme.primaryGradient) : AnyShapeStyle(Color.white.opacity(0.06)))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(isMine ? Color.white.opacity(0.08) : BlunrTheme.border, lineWidth: 1)
            )

            if !isMine { Spacer(minLength: 56) }
        }
    }

    private func loadMessages(showLoading: Bool) async {
        if showLoading {
            isLoading = true
        }

        do {
            let fetched = try await chatService.fetchMessages(matchID: match.id)
            messages = fetched
            appState.markMatchSeen(
                matchID: match.id,
                activityAt: fetched.last?.createdAt ?? match.lastMessageAt ?? match.createdAt
            )
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    private func sendMessage() async {
        let body = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !body.isEmpty else { return }

        isSending = true

        do {
            let created = try await chatService.sendMessage(matchID: match.id, body: body)
            draft = ""
            messages.append(created)
            errorMessage = nil
            dismissKeyboard()
            Haptics.success()
        } catch {
            errorMessage = error.localizedDescription
            Haptics.warning()
        }

        isSending = false
    }

    private func scrollToBottom(_ proxy: ScrollViewProxy, animated: Bool) {
        guard let lastID = messages.last?.id else { return }
        DispatchQueue.main.async {
            if animated {
                withAnimation(.easeOut(duration: 0.22)) {
                    proxy.scrollTo(lastID, anchor: .bottom)
                }
            } else {
                proxy.scrollTo(lastID, anchor: .bottom)
            }
        }
    }

    private func formattedTimestamp(_ timestamp: String) -> String {
        let date = ISO8601DateFormatter.cachedFractional.date(from: timestamp)
            ?? ISO8601DateFormatter.cachedStandard.date(from: timestamp)
        guard let date else { return "" }
        return RelativeDateTimeFormatter.chat.localizedString(for: date, relativeTo: Date())
    }

    private func dismissKeyboard() {
        isComposerFocused = false
    }

    private func unmatch() async {
        do {
            try await appState.unmatch(match)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
            Haptics.warning()
        }
    }

    private func blockMatch() async {
        guard let otherProfile = match.otherProfile else { return }
        do {
            try await appState.blockUser(otherProfile, matchID: match.id)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
            Haptics.warning()
        }
    }
}

private extension ISO8601DateFormatter {
    static let cachedFractional: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    static let cachedStandard: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()
}

private extension RelativeDateTimeFormatter {
    static let chat: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter
    }()
}

#Preview {
    NavigationStack {
        MatchChatView(
            match: MatchRecord(
                id: UUID().uuidString,
                userA: UUID().uuidString,
                userB: UUID().uuidString,
                originIntentID: UUID().uuidString,
                createdAt: ISO8601DateFormatter().string(from: Date()),
                otherProfile: MockData.previewProfile
            )
        )
        .environmentObject(AppState())
    }
}
