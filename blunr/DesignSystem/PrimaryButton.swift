import SwiftUI

struct PrimaryButton: View {
    let title: L10nKey
    var isDisabled = false
    var isLoading = false
    let action: () -> Void

    var body: some View {
        Button {
            Keyboard.dismiss()
            Haptics.tap()
            action()
        } label: {
            HStack {
                Spacer()
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text(title)
                        .font(BlunrTheme.bodyFont(17, weight: .semibold))
                }
                Spacer()
            }
            .foregroundStyle(.white)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(isDisabled ? LinearGradient(colors: [BlunrTheme.textMuted.opacity(0.4), BlunrTheme.textMuted.opacity(0.25)], startPoint: .top, endPoint: .bottom) : BlunrTheme.primaryGradient)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.white.opacity(isDisabled ? 0.08 : 0.18), lineWidth: 1)
            )
            .opacity(isDisabled ? 0.65 : 1)
        }
        .buttonStyle(.plain)
        .disabled(isDisabled || isLoading)
    }
}

#Preview {
    ZStack {
        BlunrBackground()
        VStack(spacing: 16) {
            PrimaryButton(title: L10n.CTA.apply) {}
            PrimaryButton(title: L10n.CTA.apply, isDisabled: true) {}
        }
        .padding()
    }
}
