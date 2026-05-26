import SwiftUI

struct ReportUserSheet: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    let reportedUser: UserProfile
    let matchID: String?
    let intentID: String?

    @State private var selectedCategory: ReportCategory = .fakeProfile
    @State private var note = ""
    @State private var errorMessage: String?
    @State private var isSubmitting = false

    private let categoryColumns = [GridItem(.adaptive(minimum: 136), spacing: 10)]

    var body: some View {
        NavigationStack {
            ZStack {
                BlunrBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        TopBar(title: L10n.Moderation.reportTitle) {
                            Button {
                                dismiss()
                            } label: {
                                Text(L10n.Common.close)
                                    .font(BlunrTheme.bodyFont(13, weight: .semibold))
                                    .foregroundStyle(BlunrTheme.textPrimary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Capsule().fill(Color.white.opacity(0.06)))
                                    .overlay(Capsule().stroke(BlunrTheme.border, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }

                        Text(L10n.Moderation.reportBody)
                            .font(BlunrTheme.bodyFont(15))
                            .foregroundStyle(BlunrTheme.textSecondary)

                        GlassCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text(L10n.Moderation.categoryTitle)
                                    .font(BlunrTheme.bodyFont(14, weight: .semibold))
                                    .foregroundStyle(BlunrTheme.textPrimary)

                                LazyVGrid(columns: categoryColumns, alignment: .leading, spacing: 10) {
                                    ForEach(ReportCategory.allCases) { category in
                                        OptionChip(title: category.titleKey, isSelected: selectedCategory == category) {
                                            selectedCategory = category
                                        }
                                    }
                                }
                            }
                        }

                        GlassCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(L10n.Moderation.noteTitle)
                                    .font(BlunrTheme.bodyFont(14, weight: .semibold))
                                    .foregroundStyle(BlunrTheme.textPrimary)

                                BlunrTextField(
                                    title: L10n.Moderation.notePlaceholder,
                                    text: $note,
                                    axis: .vertical,
                                    textInputAutocapitalization: .sentences
                                )
                            }
                        }

                        if let errorMessage, !errorMessage.isEmpty {
                            GlassCard(padding: 14) {
                                Text(verbatim: errorMessage)
                                    .font(BlunrTheme.bodyFont(14, weight: .medium))
                                    .foregroundStyle(BlunrTheme.warning)
                            }
                        }

                        PrimaryButton(title: L10n.CTA.report, isLoading: isSubmitting) {
                            Keyboard.dismiss()
                            Task {
                                await submit()
                            }
                        }
                    }
                    .padding(24)
                    .padding(.bottom, 32)
                }
                .interactiveKeyboardDismissal()
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .dismissKeyboardOnBackgroundTap()
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func submit() async {
        isSubmitting = true
        defer { isSubmitting = false }

        do {
            try await appState.reportUser(
                reportedUser,
                category: selectedCategory,
                note: note,
                matchID: matchID,
                intentID: intentID
            )
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
            Haptics.warning()
        }
    }
}
