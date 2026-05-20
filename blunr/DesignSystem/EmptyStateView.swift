import SwiftUI

struct EmptyStateView: View {
    let title: L10nKey
    let bodyText: L10nKey
    var systemImage = "moon.stars.fill"

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                Image(systemName: systemImage)
                    .font(.system(size: 30))
                    .foregroundStyle(BlunrTheme.blush)

                Text(title)
                    .font(BlunrTheme.displayFont(28))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(bodyText)
                    .font(BlunrTheme.bodyFont(16))
                    .foregroundStyle(BlunrTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
