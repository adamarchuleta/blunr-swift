import SwiftUI

struct NameStepView: View {
    @Binding var name: String
    let note: L10nKey
    let noteTone: ValidationTone

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 18) {
                Text(L10n.Onboarding.Step.nameTitle)
                    .font(BlunrTheme.displayFont(34))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(L10n.Onboarding.Step.nameSubtitle)
                    .font(BlunrTheme.bodyFont(16))
                    .foregroundStyle(BlunrTheme.textSecondary)

                BlunrTextField(title: L10n.Onboarding.Placeholder.name, text: $name)

                ValidationNote(text: note, tone: noteTone)
            }
        }
    }
}
