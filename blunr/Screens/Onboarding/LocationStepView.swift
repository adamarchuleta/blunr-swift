import SwiftUI

struct LocationStepView: View {
    @Binding var location: String
    let note: L10nKey
    let noteTone: ValidationTone
    @State private var searchText = ""

    private let columns = [GridItem(.adaptive(minimum: 132), spacing: 10, alignment: .leading)]

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 18) {
                Text(L10n.Onboarding.Step.locationTitle)
                    .font(BlunrTheme.displayFont(34))
                    .foregroundStyle(BlunrTheme.textPrimary)

                Text(L10n.Onboarding.Step.locationSubtitle)
                    .font(BlunrTheme.bodyFont(16))
                    .foregroundStyle(BlunrTheme.textSecondary)

                BlunrTextField(
                    title: L10n.Location.searchPlaceholder,
                    text: $searchText,
                    textInputAutocapitalization: .words
                )

                if let selectedCity = SwedenCity.canonical(from: location) {
                    HStack(spacing: 10) {
                        Image(systemName: "location.fill")
                            .foregroundStyle(BlunrTheme.blush)
                        Text(L10n.Location.selected)
                            .font(BlunrTheme.bodyFont(13, weight: .semibold))
                            .foregroundStyle(BlunrTheme.textMuted)
                        Text(verbatim: selectedCity.displayName)
                            .font(BlunrTheme.bodyFont(14, weight: .semibold))
                            .foregroundStyle(BlunrTheme.textPrimary)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(Color.white.opacity(0.04))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
                }

                VStack(alignment: .leading, spacing: 16) {
                    ForEach(filteredRegions, id: \.self) { region in
                        VStack(alignment: .leading, spacing: 10) {
                            Text(region.titleKey)
                                .font(BlunrTheme.bodyFont(12, weight: .semibold))
                                .foregroundStyle(BlunrTheme.blush)
                                .tracking(1.2)

                            LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                                ForEach(filteredCities(in: region)) { city in
                                    OptionChip(title: city.displayName, isSelected: SwedenCity.canonical(from: location) == city) {
                                        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                                            location = city.displayName
                                            searchText = ""
                                        }
                                        Keyboard.dismiss()
                                    }
                                }
                            }
                        }
                    }

                    if filteredRegions.isEmpty {
                        Text(L10n.Location.searchEmpty)
                            .font(BlunrTheme.bodyFont(14, weight: .medium))
                            .foregroundStyle(BlunrTheme.textMuted)
                    }
                }

                ValidationNote(text: note, tone: noteTone)
            }
        }
    }

    private var normalizedSearchText: String {
        SwedenCity.normalizedKey(for: searchText)
    }

    private var filteredRegions: [SwedenRegion] {
        SwedenRegion.allCases.filter { !filteredCities(in: $0).isEmpty }
    }

    private func filteredCities(in region: SwedenRegion) -> [SwedenCity] {
        let base = SwedenCity.cities(in: region)
        guard !normalizedSearchText.isEmpty else { return base }
        return base.filter { SwedenCity.normalizedKey(for: $0.displayName).contains(normalizedSearchText) }
    }
}
