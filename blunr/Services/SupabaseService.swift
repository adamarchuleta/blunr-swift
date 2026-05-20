import Foundation
import Supabase

enum SupabaseService {
    static let client = SupabaseClient(
        supabaseURL: SupabaseConfig.url,
        supabaseKey: SupabaseConfig.anonKey
    )

    static func sessionIfAvailable() async -> Session? {
        do {
            return try await client.auth.session
        } catch {
            return client.auth.currentSession
        }
    }

    static func accessToken() async -> String? {
        if let session = await sessionIfAvailable() {
            return session.accessToken
        }
        return nil
    }

    static func signOut() async {
        try? await client.auth.signOut()
    }

    static func resetLocalSession() async {
        try? await client.auth.signOut(scope: .local)
    }
}
