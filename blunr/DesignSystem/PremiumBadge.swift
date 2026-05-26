import SwiftUI

struct PremiumBadge: View {
    let status: SubscriptionStatus

    var body: some View {
        if status != .free {
            HStack(spacing: 7) {
                Image(systemName: "crown.fill")
                    .font(.system(size: 11, weight: .bold))

                Text(L10n.statusPremium)
                    .font(BlunrTheme.bodyFont(12, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(Color.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .fixedSize(horizontal: true, vertical: false)
            .background(
                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [BlunrTheme.blush, BlunrTheme.rubyBright],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(Color.white.opacity(0.18), lineWidth: 1)
            )
            .shadow(color: BlunrTheme.rubyBright.opacity(0.2), radius: 12, x: 0, y: 6)
        }
    }
}

#Preview {
    ZStack {
        BlunrBackground()
        PremiumBadge(status: .premiumYearly)
    }
}
