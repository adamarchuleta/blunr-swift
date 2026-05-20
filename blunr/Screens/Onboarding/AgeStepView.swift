import SwiftUI

struct AgeStepView: View {
    @Binding var age: String
    let note: L10nKey
    let noteTone: ValidationTone

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 18) {
                Text(L10n.Onboarding.Step.ageTitle)
                    .font(BlunrTheme.displayFont(34))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(L10n.Onboarding.Step.ageSubtitle)
                    .font(BlunrTheme.bodyFont(16))
                    .foregroundStyle(BlunrTheme.textSecondary)

                BlunrTextField(
                    title: L10n.Onboarding.Placeholder.age,
                    text: $age,
                    keyboardType: .numberPad,
                    textInputAutocapitalization: .never
                )

                ValidationNote(text: note, tone: noteTone)
            }
        }
    }
}
