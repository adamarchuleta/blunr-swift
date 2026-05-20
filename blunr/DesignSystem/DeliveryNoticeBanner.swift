import SwiftUI

struct DeliveryNoticeBanner: View {
    let notice: DeliveryNotice

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: notice.systemImage)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(BlunrTheme.blush)

            Text(verbatim: notice.message)
                .font(BlunrTheme.bodyFont(14, weight: .semibold))
                .foregroundStyle(BlunrTheme.textPrimary)
                .multilineTextAlignment(.leading)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.black.opacity(0.7))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(BlunrTheme.border, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.24), radius: 18, y: 10)
    }
}

#Preview {
    DeliveryNoticeBanner(
        notice: DeliveryNotice(
            message: "New introduction in your inbox.",
            systemImage: "tray.full.fill"
        )
    )
    .padding()
    .background(Color.black)
}
