import Foundation

enum SupabaseConfig {
    private static let fallbackURL = "https://ocgscoicczesoldqkshr.supabase.co"
    private static let fallbackAnonKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9jZ3Njb2ljY3plc29sZHFrc2hyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg5NjAyMzgsImV4cCI6MjA5NDUzNjIzOH0.vqL8TwYvN3UQ2VpvCxDop6zbF5YemGxUY_OCHr2v1xM"

    static let url: URL = {
        if let override = ProcessInfo.processInfo.environment["BLUNR_SUPABASE_URL"],
           let url = URL(string: override),
           !override.isEmpty {
            return url
        }

        if let override = Bundle.main.object(forInfoDictionaryKey: "BLUNR_SUPABASE_URL") as? String,
           let url = URL(string: override),
           !override.isEmpty {
            return url
        }

        return URL(string: fallbackURL)!
    }()

    static let anonKey: String = {
        if let override = ProcessInfo.processInfo.environment["BLUNR_SUPABASE_ANON_KEY"],
           !override.isEmpty {
            return override
        }

        if let override = Bundle.main.object(forInfoDictionaryKey: "BLUNR_SUPABASE_ANON_KEY") as? String,
           !override.isEmpty {
            return override
        }

        return fallbackAnonKey
    }()
}
