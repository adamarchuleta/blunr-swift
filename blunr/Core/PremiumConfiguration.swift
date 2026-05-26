import Foundation

enum PremiumConfiguration {
    static let monthlyProductID = "com.elrico2marltd.blunr2026.premium.monthly"
    static let yearlyProductID = "com.elrico2marltd.blunr2026.premium.yearly"
    static let legalBaseURL = "https://blunr-backend.onrender.com"

    static let termsOfUseURL = URL(string: "\(legalBaseURL)/terms?lang=sv")
    static let privacyPolicyURL = URL(string: "\(legalBaseURL)/privacy?lang=sv")
}
