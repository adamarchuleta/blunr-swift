import SwiftUI

struct BlunrBackground: View {
    @State private var animateOrbs = false

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(
                    colors: [
                        BlunrTheme.background,
                        BlunrTheme.backgroundSecondary,
                        BlunrTheme.background
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Circle()
                    .fill(BlunrTheme.ruby.opacity(0.28))
                    .frame(width: proxy.size.width * 0.72)
                    .blur(radius: 90)
                    .offset(x: animateOrbs ? proxy.size.width * 0.18 : proxy.size.width * 0.08, y: -proxy.size.height * 0.24)

                Circle()
                    .fill(BlunrTheme.blush.opacity(0.18))
                    .frame(width: proxy.size.width * 0.5)
                    .blur(radius: 80)
                    .offset(x: -proxy.size.width * 0.24, y: animateOrbs ? proxy.size.height * 0.26 : proxy.size.height * 0.18)

                RoundedRectangle(cornerRadius: 40, style: .continuous)
                    .fill(Color.white.opacity(0.03))
                    .frame(width: proxy.size.width * 0.62, height: proxy.size.height * 0.25)
                    .rotationEffect(.degrees(-18))
                    .blur(radius: 2)
                    .offset(x: proxy.size.width * 0.24, y: proxy.size.height * 0.3)

                RoundedRectangle(cornerRadius: 48, style: .continuous)
                    .stroke(Color.white.opacity(0.06), lineWidth: 1)
                    .frame(width: proxy.size.width * 0.48, height: proxy.size.height * 0.22)
                    .rotationEffect(.degrees(14))
                    .offset(x: -proxy.size.width * 0.18, y: -proxy.size.height * 0.08)
            }
            .ignoresSafeArea()
            .onAppear {
                withAnimation(.easeInOut(duration: 7).repeatForever(autoreverses: true)) {
                    animateOrbs = true
                }
            }
        }
    }
}

#Preview {
    BlunrBackground()
}
