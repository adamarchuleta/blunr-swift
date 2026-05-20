import SwiftUI

struct ProfileDetailsStepView: View {
    @Binding var heightCM: String
    @Binding var educationLevel: EducationLevel
    @Binding var jobTitle: String
    let note: L10nKey
    let noteTone: ValidationTone
    let onSkip: () -> Void

    private let columns = [GridItem(.adaptive(minimum: 132), spacing: 10, alignment: .leading)]

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 20) {
                Text(L10n.Onboarding.Step.detailsTitle)
                    .font(BlunrTheme.displayFont(34))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(L10n.Onboarding.Step.detailsSubtitle)
                    .font(BlunrTheme.bodyFont(16))
                    .foregroundStyle(BlunrTheme.textSecondary)

                BlunrTextField(
                    title: L10n.Onboarding.Placeholder.height,
                    text: $heightCM,
                    keyboardType: .numberPad,
                    textInputAutocapitalization: .never
                )

                VStack(alignment: .leading, spacing: 12) {
                    Text(L10n.Onboarding.Label.education)
                        .font(BlunrTheme.bodyFont(13, weight: .semibold))
                        .foregroundStyle(BlunrTheme.textMuted)

                    LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                        ForEach(EducationLevel.allCases.filter { $0 != .unspecified }) { level in
                            OptionChip(title: level.titleKey, isSelected: educationLevel == level) {
                                educationLevel = level
                            }
                        }
                    }
                }

                BlunrTextField(
                    title: L10n.Onboarding.Placeholder.jobTitle,
                    text: $jobTitle,
                    textInputAutocapitalization: .words
                )

                ValidationNote(text: note, tone: noteTone)

                SecondaryButton(title: L10n.CTA.skipForNow) {
                    onSkip()
                }
            }
        }
    }
}
