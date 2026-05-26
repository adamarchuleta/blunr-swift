import SwiftUI

struct OptionChip: View {
    private let label: String
    let isSelected: Bool
    let action: () -> Void

    init(title: L10nKey, isSelected: Bool, action: @escaping () -> Void) {
        self.label = title.localized
        self.isSelected = isSelected
        self.action = action
    }

    init(title: String, isSelected: Bool, action: @escaping () -> Void) {
        self.label = title
        self.isSelected = isSelected
        self.action = action
    }

    var body: some View {
        Button {
            Keyboard.dismiss()
            Haptics.selection()
            action()
        } label: {
            Text(verbatim: label)
                .font(BlunrTheme.bodyFont(15, weight: .semibold))
                .foregroundStyle(isSelected ? BlunrTheme.textPrimary : BlunrTheme.textSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
                .background(
                    Capsule()
                        .fill(backgroundStyle)
                )
                .overlay(
                    Capsule()
                        .stroke(borderColor, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    private var backgroundStyle: AnyShapeStyle {
        if isSelected {
            AnyShapeStyle(BlunrTheme.primaryGradient.opacity(0.95))
        } else {
            AnyShapeStyle(
                LinearGradient(
                    colors: [Color.white.opacity(0.07), Color.white.opacity(0.04)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
    }

    private var borderColor: Color {
        isSelected ? Color.white.opacity(0.24) : Color.white.opacity(0.1)
    }
}
