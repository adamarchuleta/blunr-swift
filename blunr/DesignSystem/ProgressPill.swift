import SwiftUI

struct ProgressPill: View {
    let current: Int
    let total: Int

    var progress: CGFloat {
        guard total > 0 else { return 0 }
        return CGFloat(current) / CGFloat(total)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            GeometryReader { proxy in
                Capsule()
                    .fill(Color.white.opacity(0.08))
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(BlunrTheme.primaryGradient)
                            .frame(width: max(progress, 0.05) * proxy.size.width)
                    }
            }
            .frame(height: 5)

            Text("\(current)/\(total)")
                .font(BlunrTheme.bodyFont(13, weight: .medium))
                .foregroundStyle(BlunrTheme.textMuted)
        }
    }
}

#Preview {
    ZStack {
        BlunrBackground()
        ProgressPill(current: 3, total: 6)
            .padding()
    }
}
