import SwiftUI
import UIKit

enum Keyboard {
    static func dismiss() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

extension View {
    func dismissKeyboardOnBackgroundTap() -> some View {
        contentShape(Rectangle())
            .simultaneousGesture(
                TapGesture().onEnded {
                    Keyboard.dismiss()
                },
                including: .gesture
            )
    }

    func interactiveKeyboardDismissal() -> some View {
        scrollDismissesKeyboard(.interactively)
    }
}
