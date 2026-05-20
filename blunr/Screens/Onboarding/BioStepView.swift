import SwiftUI

struct BioStepView: View {
    @Binding var bio: String
    let note: L10nKey
    let noteTone: ValidationTone
    let countText: String

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 18) {
                Text(L10n.Onboarding.Step.bioTitle)
                    .font(BlunrTheme.displayFont(34))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(L10n.Onboarding.Step.bioSubtitle)
                    .font(BlunrTheme.bodyFont(16))
                    .foregroundStyle(BlunrTheme.textSecondary)

                BlunrTextField(
                    title: L10n.Onboarding.Placeholder.bio,
                    text: $bio,
                    axis: .vertical,
                    textInputAutocapitalization: .sentences
                )

                ValidationNote(text: note, tone: noteTone, trailingText: countText)
            }
        }
    }
}
