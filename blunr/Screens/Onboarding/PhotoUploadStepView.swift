import PhotosUI
import SwiftUI

struct PhotoUploadStepView: View {
    @EnvironmentObject private var appState: AppState
    @Binding var photoItems: [PhotoItem]
    @State private var selectedPickerItem: PhotosPickerItem?
    @State private var isPhotoPickerPresented = false
    @State private var pendingSlotIndex: Int?
    @State private var highlightedPhotoID: String?
    @State private var didCelebrateMinimum = false

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(L10n.Onboarding.Step.photosTitle)
                            .font(BlunrTheme.displayFont(34))
                            .foregroundStyle(BlunrTheme.textPrimary)

                        Text(L10n.Onboarding.Step.photosSubtitle)
                            .font(BlunrTheme.bodyFont(16))
                            .foregroundStyle(BlunrTheme.textSecondary)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 8) {
                        Text(L10n.Onboarding.photoCount)
                            .font(BlunrTheme.bodyFont(12, weight: .semibold))
                            .foregroundStyle(BlunrTheme.textMuted)
                        Text("\(photoItems.count)/6")
                            .font(BlunrTheme.displayFont(22))
                            .foregroundStyle(BlunrTheme.textPrimary)
                            .contentTransition(.numericText())
                    }
                }

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(0..<6, id: \.self) { index in
                        let photo = photoItems[safe: index]
                        PhotoPickerTile(photo: photo, isHighlighted: photo?.id == highlightedPhotoID) {
                            pendingSlotIndex = index
                            isPhotoPickerPresented = true
                        }
                    }
                }
                .animation(.spring(response: 0.42, dampingFraction: 0.84), value: photoItems)

                PhotosPicker(selection: $selectedPickerItem, matching: .images) {
                    HStack {
                        Spacer()
                        Text(L10n.Onboarding.selectFromLibrary)
                            .font(BlunrTheme.bodyFont(15, weight: .semibold))
                            .foregroundStyle(BlunrTheme.textPrimary)
                        Spacer()
                    }
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(Color.white.opacity(0.04))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)

                ValidationNote(
                    text: photoItems.count >= 2 ? L10n.Onboarding.Hint.photosValid : L10n.Onboarding.Hint.photosInvalid,
                    tone: photoItems.count >= 2 ? .success : .warning,
                    trailingText: photoItems.count >= 2 ? nil : "\(photoItems.count)/2",
                    trailingResource: photoItems.count >= 2 ? L10n.Onboarding.photoReady : nil
                )
            }
        }
        .photosPicker(isPresented: $isPhotoPickerPresented, selection: $selectedPickerItem, matching: .images)
        .task(id: selectedPickerItem) {
            guard let selectedPickerItem,
                  let data = try? await selectedPickerItem.loadTransferable(type: Data.self)
            else { return }

            applyPickedPhoto(data)

            self.selectedPickerItem = nil
            pendingSlotIndex = nil
        }
        .onAppear {
            didCelebrateMinimum = photoItems.count >= 2
        }
    }

    private func addPhoto(_ item: PhotoItem) {
        withAnimation(.spring(response: 0.42, dampingFraction: 0.84)) {
            photoItems.append(item)
            highlightedPhotoID = item.id
        }

        if photoItems.count >= 2, !didCelebrateMinimum {
            didCelebrateMinimum = true
            Haptics.success()
        } else {
            Haptics.selection()
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.easeOut(duration: 0.22)) {
                if highlightedPhotoID == item.id {
                    highlightedPhotoID = nil
                }
            }
        }
    }

    private func applyPickedPhoto(_ data: Data) {
        let item = appState.uploadPhoto(from: data)

        guard let pendingSlotIndex else {
            guard photoItems.count < 6 else { return }
            addPhoto(item)
            return
        }

        if photoItems.indices.contains(pendingSlotIndex) {
            withAnimation(.spring(response: 0.42, dampingFraction: 0.84)) {
                photoItems[pendingSlotIndex] = PhotoItem(
                    id: item.id,
                    imageData: item.imageData,
                    imageURL: item.imageURL,
                    storagePath: item.storagePath,
                    contentType: item.contentType,
                    placeholderIndex: pendingSlotIndex
                )
                highlightedPhotoID = item.id
            }
            Haptics.selection()
        } else if photoItems.count < 6 {
            addPhoto(item)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.easeOut(duration: 0.22)) {
                if highlightedPhotoID == item.id {
                    highlightedPhotoID = nil
                }
            }
        }
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        guard indices.contains(index) else { return nil }
        return self[index]
    }
}
