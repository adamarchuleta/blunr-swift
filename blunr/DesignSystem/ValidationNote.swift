import SwiftUI

enum ValidationTone {
    case neutral
    case success
    case warning

    var color: Color {
        switch self {
        case .neutral:
            return BlunrTheme.textMuted
        case .success:
            return BlunrTheme.success
        case .warning:
            return BlunrTheme.warning
        }
    }

    var icon: String {
        switch self {
        case .neutral:
            return "sparkles"
        case .success:
            return "checkmark.circle.fill"
        case .warning:
            return "exclamationmark.circle.fill"
        }
    }
}

struct ValidationNote: View {
    let text: L10nKey
    var tone: ValidationTone = .neutral
    var trailingText: String? = nil
    var trailingResource: L10nKey? = nil

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: tone.icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(tone.color)

            Text(text)
                .font(BlunrTheme.bodyFont(13, weight: .medium))
                .foregroundStyle(tone.color)

            Spacer()

            if let trailingResource {
                Text(trailingResource)
                    .font(BlunrTheme.bodyFont(13, weight: .semibold))
                    .foregroundStyle(tone.color)
            } else if let trailingText {
                Text(verbatim: trailingText)
                    .font(BlunrTheme.bodyFont(13, weight: .semibold))
                    .foregroundStyle(tone.color)
                    .contentTransition(.numericText())
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(tone.color.opacity(0.1))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(tone.color.opacity(0.22), lineWidth: 1)
        )
    }
}
