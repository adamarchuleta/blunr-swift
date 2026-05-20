import SwiftUI

struct IntentCardView: View {
    let intent: IntentSignal

    var body: some View {
        GlassCard {
            HStack(spacing: 16) {
                PhotoPickerTile(photo: intent.senderProfile?.firstPhoto) {}
                    .frame(width: 108, height: 132)

                VStack(alignment: .leading, spacing: 10) {
                    Text("\(intent.senderProfile?.firstNameOrFallback ?? "Member"), \(intent.senderProfile?.age ?? 0)")
                        .font(BlunrTheme.bodyFont(18, weight: .semibold))
                        .foregroundStyle(BlunrTheme.textPrimary)

                    Text(intent.senderProfile?.displayLocation ?? "")
                        .font(BlunrTheme.bodyFont(13, weight: .medium))
                        .foregroundStyle(BlunrTheme.textMuted)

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
