import SwiftUI

struct IntentCardView: View {
    let intent: IntentSignal

    var body: some View {
        GlassCard {
            HStack(spacing: 16) {
                PhotoPickerTile(photo: intent.senderProfile?.firstPhoto, height: 164)
                    .frame(width: 118, height: 164)

                VStack(alignment: .leading, spacing: 10) {
                    Text("\(intent.senderProfile?.firstNameOrFallback ?? "Member"), \(intent.senderProfile?.age ?? 0)")
                        .font(BlunrTheme.bodyFont(18, weight: .semibold))
                        .foregroundStyle(BlunrTheme.textPrimary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)

                    Text(intent.senderProfile?.displayLocation ?? "")
                        .font(BlunrTheme.bodyFont(13, weight: .medium))
                        .foregroundStyle(BlunrTheme.textMuted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    if let message = intent.message, !message.isEmpty {
                        Text(verbatim: message)
                            .font(BlunrTheme.bodyFont(14))
                            .foregroundStyle(BlunrTheme.textSecondary)
                            .lineLimit(3)
                    }

                    Text(intent.status.titleKey)
                        .font(BlunrTheme.bodyFont(12, weight: .bold))
                        .foregroundStyle(BlunrTheme.blush)
                }

                Spacer()
            }
        }
    }
}
