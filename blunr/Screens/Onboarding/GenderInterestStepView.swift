import SwiftUI

struct GenderInterestStepView: View {
    @Binding var gender: GenderOption
    @Binding var interestedIn: InterestOption
    let note: L10nKey

    private let columns = [GridItem(.adaptive(minimum: 110), spacing: 12)]

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 20) {
                Text(L10n.Onboarding.Step.genderTitle)
                    .font(BlunrTheme.displayFont(34))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(L10n.Onboarding.Step.genderSubtitle)
                    .font(BlunrTheme.bodyFont(16))
                    .foregroundStyle(BlunrTheme.textSecondary)

                VStack(alignment: .leading, spacing: 12) {
                    Text(L10n.Onboarding.Label.gender)
                        .font(BlunrTheme.bodyFont(14, weight: .semibold))
                        .foregroundStyle(BlunrTheme.textMuted)

                    LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
                        ForEach(GenderOption.allCases) { option in
                            OptionChip(title: option.titleKey, isSelected: gender == option) {
                                gender = option
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text(L10n.Onboarding.Label.interestedIn)
                        .font(BlunrTheme.bodyFont(14, weight: .semibold))
                        .foregroundStyle(BlunrTheme.textMuted)

                    LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
                        ForEach(InterestOption.allCases) { option in
                            OptionChip(title: option.titleKey, isSelected: interestedIn == option) {
                                interestedIn = option
                            }
                        }
                    }
                }

                ValidationNote(text: note)
            }
        }
    }
}
