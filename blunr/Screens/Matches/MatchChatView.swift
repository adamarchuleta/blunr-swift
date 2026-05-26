import AVKit
import CoreTransferable
import PhotosUI
import SwiftUI
import UIKit
import UniformTypeIdentifiers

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
    @State private var selectedMediaItem: PhotosPickerItem?
    @State private var isShowingMediaPicker = false
    @State private var draftAttachment: DraftChatAttachment?
    @State private var previewMedia: PreviewMedia?

    private let chatService = NetworkChatService()
    private let maxChatAttachmentBytes = 30 * 1024 * 1024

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
                        HStack(alignment: .top, spacing: 14) {
                            Button {
                                dismiss()
                            } label: {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(BlunrTheme.textPrimary)
                                    .padding(14)
                                    .background(Circle().fill(Color.white.opacity(0.06)))
                                    .overlay(Circle().stroke(BlunrTheme.border, lineWidth: 1))
                            }
                            .buttonStyle(.plain)

                            Text(L10n.Matches.conversationTitle)
                                .font(BlunrTheme.displayFont(28))
                                .foregroundStyle(BlunrTheme.textPrimary)
                                .lineLimit(2)
                                .minimumScaleFactor(0.75)
                                .layoutPriority(1)

                            Spacer()

                            HStack(spacing: 10) {
                                if let location = match.otherProfile?.displayLocation, !location.isEmpty {
                                    Text(verbatim: location)
                                        .font(BlunrTheme.bodyFont(13, weight: .semibold))
                                        .foregroundStyle(BlunrTheme.textMuted)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.8)
                                        .truncationMode(.tail)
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
        .photosPicker(isPresented: $isShowingMediaPicker, selection: $selectedMediaItem, matching: .any(of: [.images, .videos]))
        .task(id: selectedMediaItem) {
            await prepareSelectedMedia()
        }
        .sheet(isPresented: $isShowingReportSheet) {
            if let otherProfile = match.otherProfile {
                ReportUserSheet(reportedUser: otherProfile, matchID: match.id, intentID: nil)
                    .environmentObject(appState)
            }
        }
        .sheet(item: $previewMedia) { media in
            ChatMediaPreview(media: media)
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
            HStack(alignment: .top, spacing: 16) {
                PhotoPickerTile(photo: match.otherProfile?.firstPhoto) {}
                    .frame(width: 112, height: 132)

                VStack(alignment: .leading, spacing: 8) {
                    Text("\(match.otherProfile?.firstNameOrFallback ?? "Member"), \(match.otherProfile?.age ?? 0)")
                        .font(BlunrTheme.displayFont(28))
                        .foregroundStyle(BlunrTheme.textPrimary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.72)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(alignment: .center, spacing: 10) {
                        Text(match.otherProfile?.displayLocation ?? "")
                            .font(BlunrTheme.bodyFont(14, weight: .medium))
                            .foregroundStyle(BlunrTheme.textMuted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .truncationMode(.tail)

                        Spacer(minLength: 0)

                        if let otherProfile = match.otherProfile {
                            PremiumBadge(status: otherProfile.subscriptionStatus)
                        }
                    }

                    Text(match.otherProfile?.bio ?? "")
                        .font(BlunrTheme.bodyFont(14))
                        .foregroundStyle(BlunrTheme.textSecondary)
                        .lineLimit(3)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Spacer(minLength: 0)
            }
        }
    }

    private var composer: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let attachment = draftAttachment {
                draftAttachmentPreview(attachment)
            }

            HStack(alignment: .bottom, spacing: 10) {
                Button {
                    isShowingMediaPicker = true
                } label: {
                    Image(systemName: "photo.on.rectangle.angled")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(BlunrTheme.textPrimary)
                        .frame(width: 42, height: 42)
                        .background(Circle().fill(Color.white.opacity(0.06)))
                        .overlay(Circle().stroke(BlunrTheme.border, lineWidth: 1))
                }
                .buttonStyle(.plain)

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
        !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || draftAttachment != nil
    }

    private func messageRow(for message: ChatMessage) -> some View {
        let isMine = message.isFrom(userID: appState.profile.id)
        let hasBody = !message.body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        return HStack {
            if isMine { Spacer(minLength: 56) }

            VStack(alignment: isMine ? .trailing : .leading, spacing: 6) {
                if let media = mediaPreview(for: message) {
                    chatMediaBubble(media: media)
                }

                if hasBody {
                    Text(verbatim: message.body)
                        .font(BlunrTheme.bodyFont(15))
                        .foregroundStyle(isMine ? Color.white : BlunrTheme.textPrimary)
                        .multilineTextAlignment(isMine ? .trailing : .leading)
                }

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
        guard !body.isEmpty || draftAttachment != nil else { return }

        isSending = true

        do {
            let created = try await chatService.sendMessage(
                matchID: match.id,
                body: body,
                attachment: draftAttachment.map { ChatUploadAttachment(data: $0.data, contentType: $0.contentType, kind: $0.kind) }
            )
            draft = ""
            draftAttachment = nil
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
        let now = Date()
        if date.timeIntervalSince(now) > 0 {
            return RelativeDateTimeFormatter.chat.localizedString(for: now, relativeTo: now)
        }
        return RelativeDateTimeFormatter.chat.localizedString(for: date, relativeTo: now)
    }

    private func dismissKeyboard() {
        isComposerFocused = false
    }

    private func prepareSelectedMedia() async {
        guard let selectedMediaItem else { return }
        defer { self.selectedMediaItem = nil }

        guard let type = selectedMediaItem.supportedContentTypes.first else {
            errorMessage = "This media type is not supported."
            return
        }

        do {
            if type.conforms(to: .image) {
                guard let rawData = try await selectedMediaItem.loadTransferable(type: Data.self) else {
                    errorMessage = "We couldn't load that media."
                    return
                }

                let payloadData = normalizeImageData(rawData)
                if payloadData.count > maxChatAttachmentBytes {
                    errorMessage = "Please keep media under 30MB."
                    return
                }

                draftAttachment = DraftChatAttachment(
                    data: payloadData,
                    contentType: type.preferredMIMEType ?? "image/jpeg",
                    kind: .image
                )
            } else if type.conforms(to: .movie) || type.conforms(to: .video) {
                guard let videoFile = try await selectedMediaItem.loadTransferable(type: PickedVideoFile.self) else {
                    errorMessage = "We couldn't load that video."
                    return
                }

                draftAttachment = try await prepareVideoAttachment(
                    from: videoFile.url,
                    fallbackContentType: type.preferredMIMEType
                )
            } else {
                errorMessage = "Only images and videos can be sent."
                return
            }

            errorMessage = nil
            Haptics.selection()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func normalizeImageData(_ data: Data) -> Data {
        guard let image = UIImage(data: data) else { return data }
        let maxDimension: CGFloat = 1600
        let aspectWidth = maxDimension / max(image.size.width, 1)
        let aspectHeight = maxDimension / max(image.size.height, 1)
        let scale = min(1, aspectWidth, aspectHeight)
        let targetSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        let rendered = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        return rendered.jpegData(compressionQuality: 0.82) ?? data
    }

    private func prepareVideoAttachment(from sourceURL: URL, fallbackContentType: String?) async throws -> DraftChatAttachment {
        let originalSize = try fileSize(at: sourceURL)
        let originalContentType = inferredVideoContentType(for: sourceURL, fallback: fallbackContentType)

        if originalSize <= maxChatAttachmentBytes {
            return DraftChatAttachment(
                data: try Data(contentsOf: sourceURL),
                contentType: originalContentType,
                kind: .video
            )
        }

        let compressedURL = try await compressVideoIfNeeded(at: sourceURL)
        let compressedSize = try fileSize(at: compressedURL)
        guard compressedSize <= maxChatAttachmentBytes else {
            throw ChatMediaPreparationError.tooLarge
        }

        return DraftChatAttachment(
            data: try Data(contentsOf: compressedURL),
            contentType: inferredVideoContentType(for: compressedURL, fallback: "video/mp4"),
            kind: .video
        )
    }

    private func fileSize(at url: URL) throws -> Int {
        let values = try url.resourceValues(forKeys: [.fileSizeKey])
        guard let fileSize = values.fileSize else {
            throw ChatMediaPreparationError.fileAccess
        }
        return fileSize
    }

    private func inferredVideoContentType(for url: URL, fallback: String?) -> String {
        if let type = UTType(filenameExtension: url.pathExtension.lowercased()),
           let mimeType = type.preferredMIMEType,
           mimeType.starts(with: "video/") {
            return mimeType
        }
        return fallback ?? "video/mp4"
    }

    private func compressVideoIfNeeded(at sourceURL: URL) async throws -> URL {
        let presets = [AVAssetExportPresetMediumQuality, AVAssetExportPresetLowQuality]

        for preset in presets {
            if let exportedURL = try await exportVideo(at: sourceURL, presetName: preset) {
                let size = try fileSize(at: exportedURL)
                if size <= maxChatAttachmentBytes {
                    return exportedURL
                }
            }
        }

        throw ChatMediaPreparationError.tooLarge
    }

    private func exportVideo(at sourceURL: URL, presetName: String) async throws -> URL? {
        let asset = AVURLAsset(url: sourceURL)
        guard let exportSession = AVAssetExportSession(asset: asset, presetName: presetName) else {
            return nil
        }

        let outputFileType: AVFileType
        let outputExtension: String
        if exportSession.supportedFileTypes.contains(.mp4) {
            outputFileType = .mp4
            outputExtension = "mp4"
        } else if exportSession.supportedFileTypes.contains(.mov) {
            outputFileType = .mov
            outputExtension = "mov"
        } else {
            return nil
        }

        let outputURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension(outputExtension)

        exportSession.outputURL = outputURL
        exportSession.outputFileType = outputFileType
        exportSession.shouldOptimizeForNetworkUse = true

        try await exportSession.export(to: outputURL, as: outputFileType)
        return outputURL
    }

    @ViewBuilder
    private func draftAttachmentPreview(_ attachment: DraftChatAttachment) -> some View {
        HStack(spacing: 12) {
            if attachment.kind == .image, let image = UIImage(data: attachment.data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            } else {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.08))
                    .frame(width: 64, height: 64)
                    .overlay {
                        Image(systemName: "video.fill")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(BlunrTheme.textPrimary)
                    }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(attachment.kind == .image ? L10n.Matches.attachmentImageReady : L10n.Matches.attachmentVideoReady)
                    .font(BlunrTheme.bodyFont(14, weight: .semibold))
                    .foregroundStyle(BlunrTheme.textPrimary)
                Text(L10n.Matches.attachmentTapRemove)
                    .font(BlunrTheme.bodyFont(12))
                    .foregroundStyle(BlunrTheme.textMuted)
            }

            Spacer()

            Button {
                draftAttachment = nil
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(BlunrTheme.textPrimary)
                    .padding(10)
                    .background(Circle().fill(Color.white.opacity(0.06)))
                    .overlay(Circle().stroke(BlunrTheme.border, lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.04))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(BlunrTheme.border, lineWidth: 1)
        )
    }

    private func mediaPreview(for message: ChatMessage) -> PreviewMedia? {
        guard let urlString = message.mediaURL,
              let url = URL(string: urlString),
              let kind = message.mediaKind
        else { return nil }
        return PreviewMedia(url: url, kind: kind)
    }

    @ViewBuilder
    private func chatMediaBubble(media: PreviewMedia) -> some View {
        switch media.kind {
        case .image:
            Button {
                previewMedia = media
            } label: {
                AsyncImage(url: media.url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .empty:
                        ZStack {
                            Color.white.opacity(0.04)
                            ProgressView().tint(BlunrTheme.blush)
                        }
                    default:
                        ZStack {
                            Color.white.opacity(0.04)
                            Image(systemName: "photo")
                                .foregroundStyle(BlunrTheme.textMuted)
                        }
                    }
                }
                .frame(width: 190, height: 210)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .buttonStyle(.plain)
        case .video:
            Button {
                previewMedia = media
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.white.opacity(0.06))
                        .frame(width: 190, height: 140)
                    VStack(spacing: 10) {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 36, weight: .medium))
                            .foregroundStyle(.white)
                        Text(L10n.Matches.attachmentVideoPlay)
                            .font(BlunrTheme.bodyFont(14, weight: .semibold))
                            .foregroundStyle(BlunrTheme.textPrimary)
                    }
                }
            }
            .buttonStyle(.plain)
        }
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

private struct DraftChatAttachment {
    let data: Data
    let contentType: String
    let kind: ChatMediaKind
}

private struct PickedVideoFile: Transferable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(importedContentType: .movie) { received in
            let originalURL = received.file
            let ext = originalURL.pathExtension.isEmpty ? "mov" : originalURL.pathExtension
            let copiedURL = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString)
                .appendingPathExtension(ext)

            if FileManager.default.fileExists(atPath: copiedURL.path) {
                try? FileManager.default.removeItem(at: copiedURL)
            }
            try FileManager.default.copyItem(at: originalURL, to: copiedURL)
            return Self(url: copiedURL)
        }
    }
}

private enum ChatMediaPreparationError: LocalizedError {
    case tooLarge
    case fileAccess

    var errorDescription: String? {
        switch self {
        case .tooLarge:
            return "This video is still over 30MB after optimization. Please trim it or choose a shorter clip."
        case .fileAccess:
            return "We couldn't read that video file."
        }
    }
}

private struct PreviewMedia: Identifiable {
    let id = UUID()
    let url: URL
    let kind: ChatMediaKind
}

private struct ChatMediaPreview: View {
    let media: PreviewMedia
    @Environment(\.dismiss) private var dismiss
    @State private var player: AVPlayer?

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()

            Group {
                switch media.kind {
                case .image:
                    AsyncImage(url: media.url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        case .empty:
                            ProgressView().tint(.white)
                        default:
                            Image(systemName: "photo")
                                .font(.system(size: 36, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.7))
                        }
                    }
                case .video:
                    if let player {
                        VideoPlayer(player: player)
                            .onAppear { player.play() }
                            .onDisappear { player.pause() }
                    } else {
                        ProgressView().tint(.white)
                    }
                }
            }

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(12)
                    .background(Circle().fill(Color.white.opacity(0.12)))
            }
            .buttonStyle(.plain)
            .padding()
        }
        .task {
            if media.kind == .video {
                player = AVPlayer(url: media.url)
            }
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
