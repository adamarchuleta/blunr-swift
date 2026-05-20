import SwiftUI

struct TopBar<Trailing: View>: View {
    let title: L10nKey
    @ViewBuilder let trailing: Trailing

    init(title: L10nKey, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.trailing = trailing()
    }

    var body: some View {
        HStack {
            Text(title)
                .font(BlunrTheme.displayFont(28))
                .foregroundStyle(BlunrTheme.textPrimary)

            Spacer()

            trailing
        }
    }
}

#Preview {
    ZStack {
        BlunrBackground()
        TopBar(title: L10n.appName) {
            StatusBadge(status: .approved)
        }
        .padding()
    }
}
