import SwiftUI

struct StatusBadge: View {
    let status: ProfileReviewStatus

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)

            Text(status.titleKey)
                .font(BlunrTheme.bodyFont(13, weight: .semibold))
                .foregroundStyle(BlunrTheme.textPrimary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Capsule().fill(color.opacity(0.14)))
        .overlay(Capsule().stroke(color.opacity(0.32), lineWidth: 1))
    }

    private var color: Color {
        switch status {
        case .approved:
            return BlunrTheme.success
        case .underReview, .submitted:
            return BlunrTheme.warning
        case .rejected:
            return BlunrTheme.rubyBright
        default:
            return BlunrTheme.blush
        }
    }
}
