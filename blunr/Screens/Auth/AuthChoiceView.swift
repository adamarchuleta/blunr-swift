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

                            HStack(spacing: 12) {
                                Rectangle()
                                    .fill(Color.white.opacity(0.08))
                                    .frame(height: 1)

                                Text(L10n.Auth.emailFallback)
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

                    Text(L10n.Auth.terms)
                        .font(BlunrTheme.bodyFont(13))
                        .foregroundStyle(BlunrTheme.textMuted)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer()
                }
                .padding(24)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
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
