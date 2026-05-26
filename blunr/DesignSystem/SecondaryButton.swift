import SwiftUI

struct SecondaryButton: View {
    let title: L10nKey
    var systemImage: String? = nil
    var isDisabled = false
    let action: () -> Void

    var body: some View {
        Button {
            Keyboard.dismiss()
            Haptics.tap()
            action()
        } label: {
            HStack(spacing: 10) {
                Spacer()
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 15, weight: .semibold))
                }
                Text(title)
                    .font(BlunrTheme.bodyFont(16, weight: .semibold))
                Spacer()
            }
            .foregroundStyle(BlunrTheme.textPrimary)
            .padding(.vertical, 17)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.white.opacity(0.04))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.white.opacity(0.16), lineWidth: 1)
            )
            .opacity(isDisabled ? 0.55 : 1)
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
    }
}
