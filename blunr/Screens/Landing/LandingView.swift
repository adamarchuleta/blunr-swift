import SwiftUI

struct LandingView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            BlunrBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {
                    Spacer(minLength: 24)

                    HStack {
                        Spacer()
                        LanguageToggle()
                            .frame(maxWidth: 184)
                    }

                    VStack(alignment: .leading, spacing: 18) {
                        Text(L10n.Landing.eyebrow)
                            .font(BlunrTheme.bodyFont(12, weight: .semibold))
                            .foregroundStyle(BlunrTheme.blush)
                            .tracking(2)

                        Text(L10n.appName)
                            .font(BlunrTheme.displayFont(64, weight: .bold))
                            .foregroundStyle(BlunrTheme.textPrimary)

                        Text(L10n.Landing.tagline)
                            .font(BlunrTheme.displayFont(42))
                            .foregroundStyle(BlunrTheme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 30)

                    GlassCard {
                        VStack(alignment: .leading, spacing: 16) {
                            Text(L10n.Landing.subtitle)
                                .font(BlunrTheme.bodyFont(18, weight: .medium))
                                .foregroundStyle(BlunrTheme.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)

                            Text(L10n.Landing.trustNote)
                                .font(BlunrTheme.bodyFont(14))
                                .foregroundStyle(BlunrTheme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    ZStack(alignment: .bottomLeading) {
                        RoundedRectangle(cornerRadius: 34, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        BlunrTheme.backgroundTertiary.opacity(0.95),
                                        Color.black.opacity(0.88)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(height: 260)
                            .overlay(
                                ZStack {
                                    Circle()
                                        .fill(BlunrTheme.ruby.opacity(0.45))
                                        .frame(width: 180, height: 180)
                                        .blur(radius: 20)
                                        .offset(x: 94, y: -46)

                                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                                        .fill(Color.white.opacity(0.08))
                                        .frame(width: 180, height: 200)
                                        .rotationEffect(.degrees(-12))
                                        .offset(x: 66, y: -16)

                                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                                        .frame(width: 160, height: 180)
                                        .rotationEffect(.degrees(14))
                                        .offset(x: -70, y: 10)
                                }
                                .clipped()
                            )

                        VStack(alignment: .leading, spacing: 10) {
                            Text(L10n.appName)
                                .font(BlunrTheme.bodyFont(16, weight: .semibold))
                                .foregroundStyle(BlunrTheme.textPrimary)
                            Text(L10n.Landing.tagline)
                                .font(BlunrTheme.displayFont(28))
                                .foregroundStyle(BlunrTheme.textPrimary)
                                .frame(maxWidth: 220, alignment: .leading)
                        }
                        .padding(24)
                    }

                    VStack(spacing: 14) {
                        PrimaryButton(title: L10n.CTA.signUp) {
                            appState.startApplication()
                        }

                        SecondaryButton(title: L10n.CTA.login) {
                            appState.startApplication()
                        }
                    }

                    Spacer(minLength: 28)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
    }
}

#Preview {
    LandingView()
        .environmentObject(AppState())
}
