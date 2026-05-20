import SwiftUI

struct PaywallFeatureRow: View {
    let title: L10nKey
    let detail: L10nKey?

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Circle()
                .fill(BlunrTheme.primaryGradient)
                .frame(width: 34, height: 34)
                .overlay(
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                )

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(BlunrTheme.bodyFont(16, weight: .medium))
                    .foregroundStyle(BlunrTheme.textPrimary)

                if let detail {
                    Text(detail)
                        .font(BlunrTheme.bodyFont(14))
                        .foregroundStyle(BlunrTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Spacer()
        }
    }
}
