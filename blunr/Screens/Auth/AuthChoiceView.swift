import AuthenticationServices
import SwiftUI

struct AuthChoiceView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack {
            ZStack {
                BlunrBackground()

                VStack(alignment: .leading, spacing: 24) {
                    HStack {
                        Button {
                            appState.closeAuthFlow()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 14, weight: .semibold))
                                Text(L10n.Common.back)
                                    .font(BlunrTheme.bodyFont(14, weight: .semibold))
                            }
                            .foregroundStyle(BlunrTheme.textPrimary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(Color.white.opacity(0.06))
                            )
                            .overlay(
                                Capsule(style: .continuous)
                                    .stroke(BlunrTheme.border, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)

                        Spacer()
                    }

                    Spacer()

                    VStack(alignment: .leading, spacing: 14) {
                        Text(L10n.Auth.title)
                            .font(BlunrTheme.displayFont(42))
                            .foregroundStyle(BlunrTheme.textPrimary)

                        Text(L10n.Auth.subtitle)
                            .font(BlunrTheme.bodyFont(17))
                            .foregroundStyle(BlunrTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    if let message = appState.authErrorMessage {
                        GlassCard(padding: 14) {
                            Text(verbatim: message)
                                .font(BlunrTheme.bodyFont(14, weight: .medium))
                                .foregroundStyle(BlunrTheme.warning)
                        }
                    }

                    GlassCard {
                        VStack(spacing: 14) {
                            SignInWithAppleButton(.continue) { request in
                                request.requestedScopes = [.fullName, .email]
                            } onCompletion: { result in
                                appState.handleAppleAuthorization(result)
                            }
                            .signInWithAppleButtonStyle(.white)
                            .frame(height: 58)
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                            )
                            .disabled(appState.isBusy)

                            Button {
                                Task {
                                    await appState.authenticateWithGoogle()
                                }
                            } label: {
                                googleButtonLabel
                            }
                            .buttonStyle(.plain)
                            .disabled(appState.isBusy)

                            HStack(spacing: 12) {
                                Rectangle()
                                    .fill(Color.white.opacity(0.08))
                                    .frame(height: 1)

                                Text(L10n.Auth.orDivider)
                                    .font(BlunrTheme.bodyFont(13, weight: .medium))
                                    .foregroundStyle(BlunrTheme.textMuted)

                                Rectangle()
                                    .fill(Color.white.opacity(0.08))
                                    .frame(height: 1)
                            }
                            .padding(.vertical, 4)

                            NavigationLink {
                                EmailLoginView()
                            } label: {
                                authButtonLabel(title: L10n.CTA.continueWithEmail, systemImage: "envelope")
                            }
                            .buttonStyle(.plain)
                            .disabled(appState.isBusy)
                        }
                    }

                    legalNotice

                    Spacer()
                }
                .padding(24)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var legalNotice: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.Auth.terms)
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

    private var googleButtonLabel: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 28, height: 28)

                Image("GoogleGMark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
            }
            .frame(width: 28)

            Text(L10n.CTA.continueWithGoogle)
                .font(BlunrTheme.bodyFont(17, weight: .semibold))
                .foregroundStyle(Color(red: 0.18, green: 0.18, blue: 0.22))

            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.white)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.black.opacity(0.06), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.12), radius: 18, y: 10)
    }

    private func authButtonLabel(title: L10nKey, systemImage: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(BlunrTheme.blush)
                .frame(width: 28)

            Text(title)
                .font(BlunrTheme.bodyFont(17, weight: .semibold))
                .foregroundStyle(BlunrTheme.textPrimary)

            Spacer()

            Image(systemName: "arrow.right")
                .foregroundStyle(BlunrTheme.textMuted)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}

#Preview {
    AuthChoiceView()
        .environmentObject(AppState())
}
