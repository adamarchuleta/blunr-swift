import Foundation
import GoogleSignIn
import Supabase

protocol AuthServicing {
    func restoreSession() async throws -> SessionEnvelope?
    func signIn(with method: AuthMethod, identifier: String) async throws -> SessionEnvelope
    func authenticateWithEmail(email: String, password: String, mode: EmailPasswordMode) async throws -> EmailPasswordAuthResult
    func signInWithApple(
        userID: String,
        email: String?,
        fullName: PersonNameComponents?,
        identityToken: String
    ) async throws -> SessionEnvelope
    func signInWithGoogle(
        email: String?,
        fullName: String?,
        identityToken: String,
        accessToken: String?
    ) async throws -> SessionEnvelope
    func signInAsGuest() async throws -> SessionEnvelope
    func signOut()
}

struct NetworkAuthService: AuthServicing {
    private let client = BackendClient()

    func restoreSession() async throws -> SessionEnvelope? {
        if let savedSession = SessionStore.load(), LocalSessionMode.usesStandaloneLocalSession(savedSession) {
            guard let profile = LocalProfileStore.load(userID: savedSession.userID) else {
                SessionStore.clear()
                return nil
            }
            return SessionEnvelope(session: savedSession, profile: profile)
        }

        if let supabaseSession = await SupabaseService.sessionIfAvailable() {
            let provisionalSession = makeSession(from: supabaseSession)
            SessionStore.save(provisionalSession)
            do {
                let envelope: SessionEnvelope = try await client.requestWithoutBody(
                    "session/restore",
                    authToken: supabaseSession.accessToken
                )
                SessionStore.save(envelope.session)
                return envelope
            } catch {
                return try await restoreSupabaseBackedSession(using: supabaseSession)
            }
        }

        guard let session = SessionStore.load() else { return nil }
        if let token = session.token, !token.isEmpty {
            let envelope: SessionEnvelope = try await client.requestWithoutBody("session/restore")
            SessionStore.save(envelope.session)
            return envelope
        }

        let profile: UserProfile = try await client.requestWithoutBody("profiles/\(session.userID)")
        return SessionEnvelope(session: session, profile: profile)
    }

    func signIn(with method: AuthMethod, identifier: String) async throws -> SessionEnvelope {
        if method == .apple {
            throw BackendError.server("Use the Apple sign-in button to continue.")
        }
        if method == .guest {
            return try await signInAsGuest()
        }
        if method == .email {
            throw BackendError.server("Use the email and password form to continue.")
        }
        if method == .google {
            throw BackendError.server("Use the Google sign-in button to continue.")
        }

        throw BackendError.server("This sign-in method is currently unavailable.")
    }

    func authenticateWithEmail(email: String, password: String, mode: EmailPasswordMode) async throws -> EmailPasswordAuthResult {
        await SupabaseService.resetLocalSession()
        SessionStore.clear()

        switch mode {
        case .signIn:
            let session = try await SupabaseService.client.auth.signIn(email: email, password: password)
            let envelope = try await restoreRemoteSession(using: session)
            return .signedIn(envelope)
        case .signUp:
            let response = try await SupabaseService.client.auth.signUp(email: email, password: password)
            switch response {
            case .session(let session):
                let envelope = try await restoreRemoteSession(using: session)
                return .signedIn(envelope)
            case .user:
                return .emailConfirmationRequired
            }
        }
    }

    func signInWithApple(
        userID _: String,
        email: String?,
        fullName: PersonNameComponents?,
        identityToken: String
    ) async throws -> SessionEnvelope {
        await SupabaseService.resetLocalSession()
        SessionStore.clear()

        let normalizedEmail = email?.trimmingCharacters(in: .whitespacesAndNewlines)
        let displayName = derivedDisplayName(email: normalizedEmail, fullName: fullName)

        let supabaseSession = try await SupabaseService.client.auth.signInWithIdToken(
            credentials: .init(
                provider: .apple,
                idToken: identityToken
            )
        )

        if let displayName, !displayName.isEmpty {
            _ = try? await SupabaseService.client.auth.update(
                user: UserAttributes(
                    data: [
                        "full_name": .string(displayName)
                    ]
                )
            )
        }

        return try await restoreRemoteSession(using: supabaseSession)
    }

    func signInWithGoogle(
        email: String?,
        fullName: String?,
        identityToken: String,
        accessToken: String?
    ) async throws -> SessionEnvelope {
        await SupabaseService.resetLocalSession()
        SessionStore.clear()

        let normalizedEmail = email?.trimmingCharacters(in: .whitespacesAndNewlines)
        let displayName = fullName?.trimmingCharacters(in: .whitespacesAndNewlines)

        let supabaseSession = try await SupabaseService.client.auth.signInWithIdToken(
            credentials: .init(
                provider: .google,
                idToken: identityToken,
                accessToken: accessToken
            )
        )

        if let displayName, !displayName.isEmpty {
            _ = try? await SupabaseService.client.auth.update(
                user: UserAttributes(
                    data: [
                        "full_name": .string(displayName)
                    ]
                )
            )
        } else if let fallbackName = derivedDisplayName(email: normalizedEmail, fullName: nil), !fallbackName.isEmpty {
            _ = try? await SupabaseService.client.auth.update(
                user: UserAttributes(
                    data: [
                        "full_name": .string(fallbackName)
                    ]
                )
            )
        }

        return try await restoreRemoteSession(using: supabaseSession)
    }

    func signInAsGuest() async throws -> SessionEnvelope {
        await SupabaseService.resetLocalSession()
        SessionStore.clear()
        let supabaseSession = try await SupabaseService.client.auth.signInAnonymously()
        return try await restoreRemoteSession(using: supabaseSession)
    }

    func signOut() {
        Task {
            await MainActor.run {
                GIDSignIn.sharedInstance.signOut()
            }
            await SupabaseService.signOut()
        }
        SessionStore.clear()
    }

    private func restoreRemoteSession(using supabaseSession: Session) async throws -> SessionEnvelope {
        let provisionalSession = makeSession(from: supabaseSession)
        SessionStore.save(provisionalSession)
        do {
            let envelope: SessionEnvelope = try await client.requestWithoutBody(
                "session/restore",
                authToken: supabaseSession.accessToken
            )
            SessionStore.save(envelope.session)
            return envelope
        } catch {
            return try await restoreSupabaseBackedSession(using: supabaseSession)
        }
    }

    private func makeSession(from supabaseSession: Session) -> UserSession {
        let user = supabaseSession.user
        let provider = user.appMetadata["provider"]?.stringValue
        let method: AuthMethod

        if user.isAnonymous {
            method = .guest
        } else if provider == "google" {
            method = .google
        } else if provider == "apple" {
            method = .apple
        } else if provider == "email" || user.email != nil {
            method = .email
        } else if user.phone != nil {
            method = .phone
        } else {
            method = .apple
        }

        return UserSession(
            userID: user.id.uuidString,
            method: method.rawValue,
            identifier: user.email ?? user.phone ?? user.id.uuidString,
            token: supabaseSession.accessToken
        )
    }

    private func derivedDisplayName(email: String?, fullName: PersonNameComponents?) -> String? {
        if let fullName {
            let formatted = PersonNameComponentsFormatter().string(from: fullName).trimmingCharacters(in: .whitespacesAndNewlines)
            if !formatted.isEmpty {
                return formatted
            }
        }

        guard let email else { return nil }
        let localPart = email.split(separator: "@").first.map(String.init) ?? ""
        let cleaned = localPart.replacingOccurrences(of: ".", with: " ").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return nil }
        return cleaned.capitalized
    }

    private func restoreSupabaseBackedSession(using supabaseSession: Session) async throws -> SessionEnvelope {
        let profile = try await SupabaseProfileStore.ensureCurrentProfile()
        let session = makeSession(from: supabaseSession)
        SessionStore.save(session)
        LocalProfileStore.save(profile)
        return SessionEnvelope(session: session, profile: profile)
    }
}

enum EmailPasswordMode {
    case signIn
    case signUp
}

enum EmailPasswordAuthResult {
    case signedIn(SessionEnvelope)
    case emailConfirmationRequired
}
