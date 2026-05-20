import SwiftUI
import UIKit

struct BlunrTextField: View {
    let title: L10nKey
    @Binding var text: String
    var axis: Axis = .horizontal
    var isSecure = false
    var keyboardType: UIKeyboardType = .default
    var textInputAutocapitalization: TextInputAutocapitalization? = .words
    var textContentType: UITextContentType? = nil
    var autocorrectionDisabled = true
    var focusBinding: FocusState<Bool>.Binding? = nil
    @FocusState private var internalFocus: Bool

    private var resolvedFocusBinding: FocusState<Bool>.Binding {
        focusBinding ?? $internalFocus
    }

    private var isFocused: Bool {
        resolvedFocusBinding.wrappedValue
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if axis == .vertical {
                TextField("", text: $text, prompt: Text(title).foregroundStyle(BlunrTheme.textMuted), axis: .vertical)
                    .focused(resolvedFocusBinding)
                    .lineLimit(4, reservesSpace: true)
                    .keyboardType(keyboardType)
                    .textInputAutocapitalization(textInputAutocapitalization)
                    .textContentType(textContentType)
                    .autocorrectionDisabled(autocorrectionDisabled)
                    .font(BlunrTheme.bodyFont(16))
                    .foregroundStyle(BlunrTheme.textPrimary)
            } else {
                if isSecure {
                    SecureField("", text: $text, prompt: Text(title).foregroundStyle(BlunrTheme.textMuted))
                        .focused(resolvedFocusBinding)
                        .keyboardType(keyboardType)
                        .textInputAutocapitalization(textInputAutocapitalization)
                        .textContentType(textContentType)
                        .autocorrectionDisabled(autocorrectionDisabled)
                        .font(BlunrTheme.bodyFont(16))
                        .foregroundStyle(BlunrTheme.textPrimary)
                } else {
                    TextField("", text: $text, prompt: Text(title).foregroundStyle(BlunrTheme.textMuted))
                        .focused(resolvedFocusBinding)
                        .keyboardType(keyboardType)
                        .textInputAutocapitalization(textInputAutocapitalization)
                        .textContentType(textContentType)
                        .autocorrectionDisabled(autocorrectionDisabled)
                        .font(BlunrTheme.bodyFont(16))
                        .foregroundStyle(BlunrTheme.textPrimary)
                }
            }

            Rectangle()
                .fill(isFocused ? BlunrTheme.rubyBright : Color.white.opacity(0.08))
                .frame(height: 1.25)
                .animation(.easeInOut(duration: 0.2), value: isFocused)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, axis == .vertical ? 18 : 16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(isFocused ? BlunrTheme.ruby.opacity(0.42) : Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}
