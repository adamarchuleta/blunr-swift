import Foundation
import GoogleSignIn

#if canImport(UIKit)
import UIKit
#endif

struct GoogleIdentityPayload {
    let email: String?
    let fullName: String?
    let idToken: String
    let accessToken: String?
}

@MainActor
struct GoogleSignInCoordinator {
    func signIn() async throws -> GoogleIdentityPayload {
        try GoogleSignInSettings.applyToSharedInstance()

        #if canImport(UIKit)
        let presenter = try RootViewControllerProvider.current()
        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: presenter)
        #else
        throw GoogleSignInRuntimeError.unsupportedPlatform
        #endif

        guard let idToken = result.user.idToken?.tokenString, !idToken.isEmpty else {
            throw GoogleSignInRuntimeError.missingIDToken
        }

        return GoogleIdentityPayload(
            email: result.user.profile?.email,
            fullName: result.user.profile?.name,
            idToken: idToken,
            accessToken: result.user.accessToken.tokenString
        )
    }
}

enum GoogleSignInRuntimeError: LocalizedError {
    case missingPresenter
    case missingIDToken
    case unsupportedPlatform

    var errorDescription: String? {
        switch self {
        case .missingPresenter:
            return "Google Sign-In could not find a screen to present from."
        case .missingIDToken:
            return "Google Sign-In did not return a usable identity token."
        case .unsupportedPlatform:
            return "Google Sign-In is only available on iOS in this build."
        }
    }
}

#if canImport(UIKit)
enum RootViewControllerProvider {
    @MainActor
    static func current() throws -> UIViewController {
        let scenes = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .filter { $0.activationState == .foregroundActive }

        let windows = scenes.flatMap(\.windows)
        let keyWindow = windows.first(where: \.isKeyWindow) ?? windows.first

        guard let rootViewController = keyWindow?.rootViewController else {
            throw GoogleSignInRuntimeError.missingPresenter
        }

        return topMostController(from: rootViewController)
    }

    private static func topMostController(from controller: UIViewController) -> UIViewController {
        if let presented = controller.presentedViewController {
            return topMostController(from: presented)
        }

        if let navigation = controller as? UINavigationController,
           let visible = navigation.visibleViewController {
            return topMostController(from: visible)
        }

        if let tab = controller as? UITabBarController,
           let selected = tab.selectedViewController {
            return topMostController(from: selected)
        }

        return controller
    }
}
#endif
