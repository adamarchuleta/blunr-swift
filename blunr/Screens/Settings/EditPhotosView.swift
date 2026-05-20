import PhotosUI
import SwiftUI

struct EditPhotosView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var workingPhotos: [PhotoItem] = []
    @State private var selectedPhotoID: String?
    @State private var selectedPickerItem: PhotosPickerItem?
    @State private var pendingAction: PendingPhotoAction = .add
    @State private var showPhotoPicker = false

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ZStack {
            BlunrBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    Text(L10n.PhotoEditor.title)
                        .font(BlunrTheme.displayFont(34))
                        .foregroundStyle(BlunrTheme.textPrimary)

                    Text(L10n.PhotoEditor.body)
                        .font(BlunrTheme.bodyFont(16))
                        .foregroundStyle(BlunrTheme.textSecondary)

                    if let selectedIndex {
                        HStack(spacing: 8) {
                            Image(systemName: "photo.fill")
                                .foregroundStyle(BlunrTheme.blush)
                            Text(L10n.PhotoEditor.selected)
                                .font(BlunrTheme.bodyFont(13, weight: .semibold))
                                .foregroundStyle(BlunrTheme.textMuted)
                            Text(verbatim: "\(selectedIndex + 1)")
                                .font(BlunrTheme.bodyFont(14, weight: .semibold))
                                .foregroundStyle(BlunrTheme.textPrimary)
                        }
                    }

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(Array(photoSlots.enumerated()), id: \.offset) { index, photo in
                            PhotoPickerTile(photo: photo, isHighlighted: selectedPhotoID == photo?.id) {
                                if let photo {
                                    selectedPhotoID = photo.id
                                    Haptics.selection()
                                } else {
                                    pendingAction = .add
                                    showPhotoPicker = true
                                }
                            }
                            .overlay(alignment: .topLeading) {
                                if photo != nil {
                                    photoBadge(index: index)
                                }
                            }
                        }
                    }
                    .animation(.spring(response: 0.38, dampingFraction: 0.86), value: workingPhotos)

                    GlassCard(padding: 14) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(L10n.PhotoEditor.primaryHint)
                                .font(BlunrTheme.bodyFont(15))
                                .foregroundStyle(BlunrTheme.textSecondary)

                            if selectedIndex == nil {
                                Text(L10n.PhotoEditor.selectionHint)
                                    .font(BlunrTheme.bodyFont(13, weight: .medium))
                                    .foregroundStyle(BlunrTheme.textMuted)
                            }

                            VStack(spacing: 10) {
                                editorActionButton(
                                    title: selectedIndex == nil ? L10n.PhotoEditor.add : L10n.PhotoEditor.replace,
                                    systemImage: selectedIndex == nil ? "plus" : "arrow.triangle.2.circlepath",
                                    isDisabled: selectedIndex == nil && workingPhotos.count >= 6
                                ) {
                                    pendingAction = selectedIndex == nil ? .add : .replace(selectedIndex!)
                                    showPhotoPicker = true
                                }

                                HStack(spacing: 10) {
                                    editorActionButton(
                                        title: L10n.PhotoEditor.makePrimary,
                                        systemImage: "star.fill",
                                        isDisabled: selectedIndex == nil || selectedIndex == 0
                                    ) {
                                        guard let selectedIndex else { return }
                                        makePrimary(selectedIndex)
                                    }

                                    editorActionButton(
                                        title: L10n.PhotoEditor.remove,
                                        systemImage: "trash",
                                        isDisabled: selectedIndex == nil
                                    ) {
                                        guard let selectedIndex else { return }
                                        removePhoto(at: selectedIndex)
                                    }
                                }

                                HStack(spacing: 10) {
                                    editorActionButton(
                                        title: L10n.PhotoEditor.moveEarlier,
                                        systemImage: "arrow.left",
                                        isDisabled: selectedIndex == nil || selectedIndex == 0
                                    ) {
                                        guard let selectedIndex else { return }
                                        movePhoto(from: selectedIndex, to: selectedIndex - 1)
                                    }

                                    editorActionButton(
                                        title: L10n.PhotoEditor.moveLater,
                                        systemImage: "arrow.right",
                                        isDisabled: selectedIndex == nil || selectedIndex == workingPhotos.count - 1
                                    ) {
                                        guard let selectedIndex else { return }
                                        movePhoto(from: selectedIndex, to: selectedIndex + 1)
                                    }
                                }
                            }
                        }
                    }

                    ValidationNote(
                        text: workingPhotos.count >= 2 ? L10n.PhotoEditor.ready : L10n.PhotoEditor.minimum,
                        tone: workingPhotos.count >= 2 ? .success : .warning,
                        trailingText: workingPhotos.count >= 2 ? nil : "\(workingPhotos.count)/2"
                    )

                    if let message = appState.authErrorMessage {
                        GlassCard(padding: 14) {
                            Text(verbatim: message)
                                .font(BlunrTheme.bodyFont(14, weight: .medium))
                                .foregroundStyle(BlunrTheme.warning)
                        }
                    }

                    PrimaryButton(
                        title: L10n.PhotoEditor.save,
                        isDisabled: !canSave,
                        isLoading: appState.isBusy
                    ) {
                        Task {
                            let didSave = await appState.updatePhotoItems(normalized(workingPhotos))
                            if didSave {
                                dismiss()
                            }
                        }
                    }
                }
                .padding(24)
            }
        }
        .onAppear {
            workingPhotos = normalized(appState.profile.photoItems)
            selectedPhotoID = workingPhotos.first?.id
        }
        .photosPicker(isPresented: $showPhotoPicker, selection: $selectedPickerItem, matching: .images)
        .task(id: selectedPickerItem) {
            guard let selectedPickerItem,
                  let data = try? await selectedPickerItem.loadTransferable(type: Data.self)
            else { return }

            handlePickedPhoto(data)
            self.selectedPickerItem = nil
        }
    }

    private var selectedIndex: Int? {
        guard let selectedPhotoID else { return nil }
        return workingPhotos.firstIndex(where: { $0.id == selectedPhotoID })
    }

    private var canSave: Bool {
        workingPhotos.count >= 2 && normalized(workingPhotos) != normalized(appState.profile.photoItems)
    }

    private var photoSlots: [PhotoItem?] {
        Array(workingPhotos.prefix(6)).map(Optional.some) + Array(repeating: nil, count: max(0, 6 - workingPhotos.count))
    }

    private func handlePickedPhoto(_ data: Data) {
        switch pendingAction {
        case .add:
            guard workingPhotos.count < 6 else { return }
            var item = appState.uploadPhoto(from: data)
            item.placeholderIndex = workingPhotos.count
            withAnimation(.spring(response: 0.35, dampingFraction: 0.84)) {
                workingPhotos = normalized(workingPhotos + [item])
                selectedPhotoID = item.id
            }
        case .replace(let index):
            guard workingPhotos.indices.contains(index) else { return }
            var item = appState.uploadPhoto(from: data)
            item.placeholderIndex = index
            withAnimation(.spring(response: 0.35, dampingFraction: 0.84)) {
                workingPhotos[index] = item
                workingPhotos = normalized(workingPhotos)
                selectedPhotoID = item.id
            }
        }

        Haptics.success()
    }

    private func removePhoto(at index: Int) {
        guard workingPhotos.indices.contains(index) else { return }

        withAnimation(.spring(response: 0.35, dampingFraction: 0.86)) {
            workingPhotos.remove(at: index)
            workingPhotos = normalized(workingPhotos)
            selectedPhotoID = workingPhotos.indices.contains(min(index, workingPhotos.count - 1)) ? workingPhotos[min(index, workingPhotos.count - 1)].id : nil
        }

        Haptics.selection()
    }

    private func movePhoto(from source: Int, to destination: Int) {
        guard workingPhotos.indices.contains(source), workingPhotos.indices.contains(destination), source != destination else { return }

        withAnimation(.spring(response: 0.35, dampingFraction: 0.86)) {
            workingPhotos.swapAt(source, destination)
            workingPhotos = normalized(workingPhotos)
            selectedPhotoID = workingPhotos[destination].id
        }

        Haptics.selection()
    }

    private func makePrimary(_ index: Int) {
        guard workingPhotos.indices.contains(index), index != 0 else { return }
        var reordered = workingPhotos
        let item = reordered.remove(at: index)
        reordered.insert(item, at: 0)

        withAnimation(.spring(response: 0.36, dampingFraction: 0.86)) {
            workingPhotos = normalized(reordered)
            selectedPhotoID = workingPhotos.first?.id
        }

        Haptics.success()
    }

    private func normalized(_ items: [PhotoItem]) -> [PhotoItem] {
        items.enumerated().map { index, photo in
            var copy = photo
            copy.placeholderIndex = index
            return copy
        }
    }

    @ViewBuilder
    private func photoBadge(index: Int) -> some View {
        let isPrimary = index == 0

        HStack(spacing: 6) {
            if isPrimary {
                Image(systemName: "crown.fill")
                    .font(.system(size: 10, weight: .bold))
            }
            Text(verbatim: "\(index + 1)")
                .font(BlunrTheme.bodyFont(11, weight: .bold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(Capsule().fill(isPrimary ? AnyShapeStyle(BlunrTheme.primaryGradient) : AnyShapeStyle(Color.black.opacity(0.46))))
        .padding(10)
    }

    private func editorActionButton(title: L10nKey, systemImage: String, isDisabled: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.system(size: 13, weight: .semibold))
                Text(title)
                    .font(BlunrTheme.bodyFont(14, weight: .semibold))
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(BlunrTheme.textPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white.opacity(0.04))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .opacity(isDisabled ? 0.45 : 1)
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
    }
}

private enum PendingPhotoAction {
    case add
    case replace(Int)
}

#Preview {
    EditPhotosView()
        .environmentObject(AppState())
}
