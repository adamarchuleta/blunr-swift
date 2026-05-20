import StoreKit
import SwiftUI

struct PremiumView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var subscriptionManager: SubscriptionManager
    @State private var selectedPlan: SubscriptionStatus = .premiumYearly

    var body: some View {
        NavigationStack {
            ZStack {
                BlunrBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 22) {
                        Text(L10n.Premium.title)
                            .font(BlunrTheme.displayFont(40))
                            .foregroundStyle(BlunrTheme.textPrimary)

                        Text(L10n.Premium.subtitle)
                            .font(BlunrTheme.bodyFont(17))
                            .foregroundStyle(BlunrTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)

                        if appState.effectiveSubscriptionStatus != .free {
                            GlassCard {
                                HStack {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text(L10n.Premium.activeBadge)
                                            .font(BlunrTheme.bodyFont(13, weight: .bold))
                                            .foregroundStyle(BlunrTheme.blush)

                                        Text(appState.effectiveSubscriptionStatus == .premiumYearly ? L10n.Premium.yearly : L10n.Premium.monthly)
                                            .font(BlunrTheme.bodyFont(18, weight: .semibold))
                                            .foregroundStyle(BlunrTheme.textPrimary)
                                    }

                                    Spacer()

                                    StatusBadge(status: .approved)
                                }
                            }
                        }

                        messageCard(text: subscriptionManager.infoMessage, tone: .success)
                        messageCard(text: subscriptionManager.errorMessage, tone: .warning)

                        GlassCard {
                            VStack(spacing: 16) {
                                PaywallFeatureRow(
                                    title: L10n.Premium.featureInterestLimitTitle,
                                    detail: L10n.Premium.featureInterestLimitBody
                                )
                                PaywallFeatureRow(
                                    title: L10n.Premium.featureSupportTitle,
                                    detail: L10n.Premium.featureSupportBody
                                )
                                PaywallFeatureRow(
                                    title: L10n.Premium.featureSortingTitle,
                                    detail: L10n.Premium.featureSortingBody
                                )
                                PaywallFeatureRow(
                                    title: L10n.Premium.featureFiltersTitle,
                                    detail: L10n.Premium.featureFiltersBody
                                )
                                PaywallFeatureRow(
                                    title: L10n.Premium.featureShortlistTitle,
                                    detail: L10n.Premium.featureShortlistBody
                                )
                                PaywallFeatureRow(
                                    title: L10n.Premium.featurePriorityTitle,
                                    detail: L10n.Premium.featurePriorityBody
                                )
                            }
                        }

                        VStack(spacing: 14) {
                            planCard(
                                title: L10n.Premium.monthly,
                                price: subscriptionManager.priceText(for: .premiumMonthly),
                                status: .premiumMonthly,
                                badge: nil
                            )

                            planCard(
                                title: L10n.Premium.yearly,
                                price: subscriptionManager.priceText(for: .premiumYearly),
                                status: .premiumYearly,
                                badge: L10n.Premium.yearlyBadge
                            )
                        }

                        VStack(spacing: 12) {
                            PrimaryButton(
                                title: subscriptionManager.isCurrentPlan(selectedPlan) ? L10n.Premium.currentPlan : L10n.CTA.upgrade,
                                isDisabled: !canPurchaseSelectedPlan,
                                isLoading: subscriptionManager.isPurchasing
                            ) {
                                Task {
                                    await appState.selectSubscription(selectedPlan)
                                }
                            }

                            SecondaryButton(title: L10n.CTA.restorePurchases, systemImage: "arrow.clockwise", isDisabled: subscriptionManager.isRestoring) {
                                Task {
                                    await appState.restorePurchases()
                                }
                            }

                            if subscriptionManager.isRestoring {
                                HStack(spacing: 10) {
                                    ProgressView()
                                        .tint(BlunrTheme.blush)
                                    Text(L10n.Common.loading)
                                        .font(BlunrTheme.bodyFont(14, weight: .medium))
                                        .foregroundStyle(BlunrTheme.textSecondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.top, 4)
                            }
                        }

                        GlassCard {
                            VStack(alignment: .leading, spacing: 14) {
                                Text(L10n.Premium.disclaimer)
                                    .font(BlunrTheme.bodyFont(13))
                                    .foregroundStyle(BlunrTheme.textMuted)
                                    .fixedSize(horizontal: false, vertical: true)

                                HStack(spacing: 16) {
                                    if let termsURL = PremiumConfiguration.termsOfUseURL {
                                        Link(destination: termsURL) {
                                            Text(L10n.Premium.legalTerms)
                                                .font(BlunrTheme.bodyFont(13, weight: .semibold))
                                                .foregroundStyle(BlunrTheme.blush)
                                        }
                                    }

                                    if let privacyURL = PremiumConfiguration.privacyPolicyURL {
                                        Link(destination: privacyURL) {
                                            Text(L10n.Premium.legalPrivacy)
                                                .font(BlunrTheme.bodyFont(13, weight: .semibold))
                                                .foregroundStyle(BlunrTheme.blush)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(24)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .task {
            await subscriptionManager.prepare()
            if appState.effectiveSubscriptionStatus != .free {
                selectedPlan = appState.effectiveSubscriptionStatus
            }
        }
        .onChange(of: appState.effectiveSubscriptionStatus) { _, newValue in
            guard newValue != .free else { return }
            selectedPlan = newValue
        }
    }

    private var canPurchaseSelectedPlan: Bool {
        !subscriptionManager.isCurrentPlan(selectedPlan) && subscriptionManager.product(for: selectedPlan) != nil
    }

    @ViewBuilder
    private func messageCard(text: String?, tone: MessageTone) -> some View {
        if let text, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            GlassCard(padding: 14) {
                Text(verbatim: text)
                    .font(BlunrTheme.bodyFont(14, weight: .medium))
                    .foregroundStyle(tone.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func planCard(title: L10nKey, price: String, status: SubscriptionStatus, badge: L10nKey?) -> some View {
        let isSelected = selectedPlan == status
        let isCurrent = subscriptionManager.isCurrentPlan(status)

        return Button {
            selectedPlan = status
            subscriptionManager.clearMessages()
        } label: {
            GlassCard {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 10) {
                            Text(title)
                                .font(BlunrTheme.bodyFont(18, weight: .semibold))
                                .foregroundStyle(BlunrTheme.textPrimary)

                            if let badge, !isCurrent {
                                Text(badge)
                                    .font(BlunrTheme.bodyFont(12, weight: .bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Capsule().fill(BlunrTheme.primaryGradient))
                            }

                            if isCurrent {
                                Text(L10n.Premium.activeBadge)
                                    .font(BlunrTheme.bodyFont(12, weight: .bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Capsule().fill(Color.green.opacity(0.85)))
                            }
                        }

                        Text(verbatim: price)
                            .font(BlunrTheme.bodyFont(15))
                            .foregroundStyle(BlunrTheme.textSecondary)
                    }

                    Spacer()

                    Circle()
                        .stroke(isSelected ? BlunrTheme.rubyBright : Color.white.opacity(0.16), lineWidth: 2)
                        .frame(width: 24, height: 24)
                        .overlay {
                            if isSelected {
                                Circle()
                                    .fill(BlunrTheme.rubyBright)
                                    .frame(width: 10, height: 10)
                            }
                        }
                }
            }
        }
        .buttonStyle(.plain)
    }
}

private enum MessageTone {
    case success
    case warning

    var color: Color {
        switch self {
        case .success:
            return BlunrTheme.blush
        case .warning:
            return BlunrTheme.warning
        }
    }
}

#Preview {
    PremiumView()
        .environmentObject(AppState())
        .environmentObject(SubscriptionManager())
}
