import SwiftUI

struct GlassCard<Content: View>: View {
    private let padding: CGFloat
    @ViewBuilder private let content: Content

    init(padding: CGFloat = 20, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(.ultraThinMaterial.opacity(0.22))
            .background(BlunrTheme.surfaceGradient.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(BlunrTheme.border, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.28), radius: 24, y: 16)
    }
}

#Preview {
    ZStack {
        BlunrBackground()
        GlassCard {
            Text("Blunr")
                .foregroundStyle(BlunrTheme.textPrimary)
        }
        .padding()
    }
}
