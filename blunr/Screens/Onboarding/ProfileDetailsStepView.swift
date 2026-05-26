import SwiftUI

struct ProfileDetailsStepView: View {
    @Binding var heightCM: String
    @Binding var educationLevel: EducationLevel
    @Binding var jobTitle: String
    let note: L10nKey
    let noteTone: ValidationTone
    let onSkip: () -> Void

    private let columns = [GridItem(.adaptive(minimum: 118), spacing: 10, alignment: .leading)]

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                SignalConstellationHeader(
                    title: L10n.Onboarding.Step.detailsTitle,
                    subtitle: L10n.Onboarding.Step.detailsSubtitle,
                    systemImage: "person.text.rectangle.fill",
                    metricText: nil
                )

                SignalInputDeck(title: L10n.Onboarding.Step.detailsTitle, systemImage: "slider.horizontal.3") {
                    BlunrTextField(
                        title: L10n.Onboarding.Placeholder.height,
                        text: $heightCM,
                        keyboardType: .numberPad,
                        textInputAutocapitalization: .never
                    )
                }

                SignalSection(
                    title: L10n.Onboarding.Label.education,
                    systemImage: "graduationcap.fill",
                    count: educationLevel == .unspecified ? 0 : 1
                ) {
                    LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                        ForEach(EducationLevel.allCases.filter { $0 != .unspecified }) { level in
                            SignalTile(title: level.titleKey, systemImage: level.signalIcon, isSelected: educationLevel == level) {
                                educationLevel = level
                            }
                        }
                    }
                }

                SignalInputDeck(title: L10n.Onboarding.Placeholder.jobTitle, systemImage: "briefcase.fill") {
                    BlunrTextField(
                        title: L10n.Onboarding.Placeholder.jobTitle,
                        text: $jobTitle,
                        textInputAutocapitalization: .words
                    )
                }

                ValidationNote(text: note, tone: noteTone)

                SecondaryButton(title: L10n.CTA.skipForNow) {
                    onSkip()
                }
            }
        }
    }
}
