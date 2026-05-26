import SwiftUI

struct PhotoPickerTile: View {
    var photo: PhotoItem?
    var isHighlighted = false
    var height: CGFloat = 152
    var action: (() -> Void)? = nil

    var body: some View {
        Group {
            if let action {
                Button(action: action) {
                    tileBody
                }
                .buttonStyle(.plain)
            } else {
                tileBody
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: isHighlighted)
    }

    private var tileBody: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: tileColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            photoContent
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(isHighlighted ? BlunrTheme.blush.opacity(0.95) : Color.white.opacity(0.12), lineWidth: isHighlighted ? 1.6 : 1)
        )
        .overlay(alignment: .topTrailing) {
            if isHighlighted, photo != nil {
                Image(systemName: "sparkles")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(9)
                    .background(Circle().fill(BlunrTheme.primaryGradient))
                    .padding(10)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .scaleEffect(isHighlighted ? 1.03 : 1)
        .shadow(color: isHighlighted ? BlunrTheme.rubyBright.opacity(0.3) : .clear, radius: 18, y: 12)
    }

    private var tileColors: [Color] {
        guard let photo else {
            return [Color.white.opacity(0.08), Color.white.opacity(0.03)]
        }

        switch photo.placeholderIndex % 4 {
        case 0:
            return [BlunrTheme.ruby.opacity(0.72), BlunrTheme.backgroundTertiary]
        case 1:
            return [BlunrTheme.blush.opacity(0.65), BlunrTheme.backgroundSecondary]
        case 2:
            return [Color.white.opacity(0.14), BlunrTheme.backgroundTertiary]
        default:
            return [BlunrTheme.rubyBright.opacity(0.65), Color.black.opacity(0.9)]
        }
    }

    @ViewBuilder
    private var photoContent: some View {
        if let photo, let data = photo.imageData, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else if let photo, let imageURL = photo.imageURL, let url = URL(string: imageURL) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    photoFallbackContent
                case .empty:
                    ZStack {
                        Color.white.opacity(0.02)
                        ProgressView()
                            .tint(BlunrTheme.blush)
                    }
                @unknown default:
                    photoFallbackContent
                }
            }
        } else if photo != nil {
            photoFallbackContent
        } else {
            VStack(spacing: 10) {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .semibold))
                Text(L10n.Onboarding.Step.photosTitle)
                    .font(BlunrTheme.bodyFont(13, weight: .medium))
            }
            .foregroundStyle(BlunrTheme.textSecondary)
        }
    }

    private var photoFallbackContent: some View {
        Image(systemName: "sparkles")
            .font(.system(size: 28, weight: .medium))
            .foregroundStyle(BlunrTheme.textPrimary)
    }
}
