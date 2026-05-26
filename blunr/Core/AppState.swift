import Combine
import AuthenticationServices
import Foundation
import SwiftUI

enum AppRoute {
    case landing
    case auth
    case ageVerification
    case onboarding
    case applicationReceived
    case reviewPending
    case reviewRejected
    case accountSuspended
    case home
}

enum AuthMethod: String {
    case phone
    case email
    case google
    case apple
    case guest

    var backendValue: String { rawValue }
}

enum HomeTab: Hashable {
    case discover
    case explore
    case inbox
    case matches
    case profile
    case settings
    case premium
}

@MainActor
final class AppState: ObservableObject {
    @Published var route: AppRoute = .landing
    @Published var profile: UserProfile
    @Published var session: UserSession?
    @Published var appLanguage = LanguageStore.load()
    @Published var isAuthenticated = false
    @Published var isAgeBlocked = false
    @Published var isBusy = false
    @Published var authErrorMessage: String?
    @Published var authInfoMessage: String?
    @Published var homeDataErrorMessage: String?
    @Published var discoveryProfiles: [UserProfile] = []
    @Published var exploreSections: [ExploreSection] = []
    @Published var inboxItems: [IntentSignal] = []
    @Published var matches: [MatchRecord] = []
    @Published var unreadInboxCount = 0
    @Published var unreadMatchesCount = 0
    @Published var deliveryNotice: DeliveryNotice?
    @Published var selectedHomeTab: HomeTab = .discover
    @Published var selectedDiscoveryRadius = DiscoveryRadiusStore.load()

    private let authService: AuthServicing
    private let profileService: ProfileServicing
    private let photoUploadService: PhotoUploadServicing
    private let reviewService: ReviewServicing
    private let subscriptionService: SubscriptionServicing
    private let discoveryService: DiscoveryServicing
    private let intentService: IntentServicing
    private let matchService: MatchServicing
    private let moderationService: ModerationServicing
    let subscriptionManager: SubscriptionManager
    private var isRefreshingHomeData = false
    private var queuedHomeDataRefresh = false
    private var deliveryState = DeliveryStateSnapshot()
    private var deliveryUserID = ""
    private var deliveryNoticeTask: Task<Void, Never>?

    init(
        authService: AuthServicing,
        profileService: ProfileServicing,
        photoUploadService: PhotoUploadServicing,
        reviewService: ReviewServicing,
        subscriptionService: SubscriptionServicing,
        discoveryService: DiscoveryServicing,
        intentService: IntentServicing,
        matchService: MatchServicing,
        moderationService: ModerationServicing,
        subscriptionManager: SubscriptionManager? = nil
    ) {
        self.authService = authService
        self.profileService = profileService
        self.photoUploadService = photoUploadService
        self.reviewService = reviewService
        self.subscriptionService = subscriptionService
        self.discoveryService = discoveryService
        self.intentService = intentService
        self.matchService = matchService
        self.moderationService = moderationService
        self.subscriptionManager = subscriptionManager ?? SubscriptionManager()
        self.profile = profileService.makeStarterProfile()
        LocalizationBundle.apply(language: appLanguage)

        self.subscriptionManager.onStatusChange = { [weak self] status in
            guard let self else { return }
            await self.reconcileSubscriptionStatus(status)
        }

        Task {
            await self.subscriptionManager.prepare()
            await restoreSessionIfPossible()
        }
    }

    convenience init() {
        self.init(
            authService: NetworkAuthService(),
            profileService: NetworkProfileService(),
            photoUploadService: MockPhotoUploadService(),
            reviewService: NetworkReviewService(),
            subscriptionService: NetworkSubscriptionService(),
            discoveryService: NetworkDiscoveryService(),
            intentService: NetworkIntentService(),
            matchService: NetworkMatchService(),
            moderationService: NetworkModerationService()
        )
    }

    var shouldShowInbox: Bool {
        profile.gender == .woman
    }

    var locale: Locale {
        Locale(identifier: appLanguage.localeIdentifier)
    }

    var effectiveSubscriptionStatus: SubscriptionStatus {
        if subscriptionManager.hasLoadedEntitlements {
            return subscriptionManager.activeStatus
        }
        return profile.subscriptionStatus
    }

    func startApplication() {
        authErrorMessage = nil
        authInfoMessage = nil
        homeDataErrorMessage = nil
        route = .auth
    }

    func closeAuthFlow() {
        authErrorMessage = nil
        authInfoMessage = nil
        homeDataErrorMessage = nil
        clearDeliveryNotice()
        route = .landing
        Haptics.selection()
    }

    func updateAppLanguage(_ language: AppLanguage) {
        guard appLanguage != language else { return }
        appLanguage = language
        LanguageStore.save(language)
        LocalizationBundle.apply(language: language)
        Haptics.selection()
    }

    func restoreSessionIfPossible() async {
        do {
            guard let envelope = try await authService.restoreSession() else { return }
            applySession(envelope)
            await reconcileSubscriptionStatus(subscriptionManager.activeStatus)
            if route == .home {
                await refreshHomeData()
            }
        } catch {
            authService.signOut()
        }
    }

    func authenticate(using method: AuthMethod, identifier: String) async {
        let normalized = identifier.trimmingCharacters(in: .whitespacesAndNewlines)
        let effectiveIdentifier = normalized
        guard !effectiveIdentifier.isEmpty else {
            authErrorMessage = "Please enter your details to continue."
            authInfoMessage = nil
            return
        }

        isBusy = true
        authErrorMessage = nil
        authInfoMessage = nil

        do {
            let envelope = try await authService.signIn(with: method, identifier: effectiveIdentifier)
            applySession(envelope)
            await reconcileSubscriptionStatus(subscriptionManager.activeStatus)
            Haptics.success()
            if route == .home {
                await refreshHomeData()
            }
        } catch {
            authErrorMessage = error.localizedDescription
            Haptics.warning()
        }

        isBusy = false
    }

    func authenticateWithEmail(email: String, password: String, mode: EmailPasswordMode) async {
        let normalized = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard normalized.contains("@") else {
            authErrorMessage = "Enter a valid email address."
            authInfoMessage = nil
            Haptics.warning()
            return
        }

        let normalizedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        guard normalizedPassword.count >= 8 else {
            authErrorMessage = "Enter a password with at least 8 characters."
            authInfoMessage = nil
            Haptics.warning()
            return
        }

        isBusy = true
        authErrorMessage = nil
        authInfoMessage = nil

        do {
            let result = try await authService.authenticateWithEmail(
                email: normalized,
                password: normalizedPassword,
                mode: mode
            )

            switch result {
            case .signedIn(let envelope):
                applySession(envelope)
                await reconcileSubscriptionStatus(subscriptionManager.activeStatus)
                Haptics.success()
                if route == .home {
                    await refreshHomeData()
                }
            case .emailConfirmationRequired:
                authInfoMessage = "Check your email to confirm your account, then come back and sign in."
                Haptics.success()
            }
        } catch {
            authErrorMessage = error.localizedDescription
            Haptics.warning()
        }

        isBusy = false
    }

    func handleAppleAuthorization(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
                authErrorMessage = "Apple Sign In returned an invalid credential."
                Haptics.warning()
                return
            }
            guard
                let identityToken = credential.identityToken,
                let identityTokenString = String(data: identityToken, encoding: .utf8),
                !identityTokenString.isEmpty
            else {
                authErrorMessage = "Apple Sign In did not return a usable identity token."
                Haptics.warning()
                return
            }
            Task {
                await authenticateWithApple(credential, identityToken: identityTokenString)
            }

        case .failure(let error):
            if let authError = error as? ASAuthorizationError, authError.code == .canceled {
                return
            }
            authErrorMessage = error.localizedDescription
            Haptics.warning()
        }
    }

    func authenticateWithGoogle() async {
        isBusy = true
        authErrorMessage = nil
        authInfoMessage = nil

        do {
            let identity = try await GoogleSignInCoordinator().signIn()
            let envelope = try await authService.signInWithGoogle(
                email: identity.email,
                fullName: identity.fullName,
                identityToken: identity.idToken,
                accessToken: identity.accessToken
            )
            applySession(envelope)
            await reconcileSubscriptionStatus(subscriptionManager.activeStatus)
            Haptics.success()
            if route == .home {
                await refreshHomeData()
            }
        } catch {
            authErrorMessage = error.localizedDescription
            Haptics.warning()
        }

        isBusy = false
    }

    func continueAsGuest() async {
        isBusy = true
        authErrorMessage = nil
        authInfoMessage = nil

        do {
            let envelope = try await authService.signInAsGuest()
            applySession(envelope)
            await reconcileSubscriptionStatus(subscriptionManager.activeStatus)
            Haptics.success()
            if route == .home {
                await refreshHomeData()
            }
        } catch {
            authErrorMessage = error.localizedDescription
            Haptics.warning()
        }

        isBusy = false
    }

    private func authenticateWithApple(_ credential: ASAuthorizationAppleIDCredential, identityToken: String) async {
        isBusy = true
        authErrorMessage = nil
        authInfoMessage = nil

        do {
            let envelope = try await authService.signInWithApple(
                userID: credential.user,
                email: credential.email,
                fullName: credential.fullName,
                identityToken: identityToken
            )
            applySession(envelope)
            await reconcileSubscriptionStatus(subscriptionManager.activeStatus)
            Haptics.success()
            if route == .home {
                await refreshHomeData()
            }
        } catch {
            authErrorMessage = error.localizedDescription
            Haptics.warning()
        }

        isBusy = false
    }

    func verifyAge(isAdult: Bool) {
        if isAdult {
            isAgeBlocked = false
            profile.reviewStatus = .onboardingIncomplete
            route = .onboarding
            Haptics.success()
        } else {
            isAgeBlocked = true
            Haptics.warning()
        }
    }

    func submitInstagram(handle: String) async {
        isBusy = true

        do {
            profile = try await profileService.updatingInstagram(handle: handle, for: profile)
            if profile.reviewStatus != .approved && profile.reviewStatus != .underReview && profile.reviewStatus != .submitted {
                profile.reviewStatus = .onboardingIncomplete
            }

            Haptics.success()
            switch profile.reviewStatus {
            case .underReview, .submitted:
                route = .reviewPending
            case .approved:
                selectedHomeTab = defaultHomeTab(for: profile)
                route = .home
                await refreshHomeData()
            default:
                route = .onboarding
            }
        } catch {
            authErrorMessage = error.localizedDescription
            Haptics.warning()
        }

        isBusy = false
    }

    func completeOnboarding(_ answers: OnboardingAnswer) async {
        isBusy = true

        do {
            profile = try await profileService.applying(onboarding: answers, to: profile)
            Haptics.success()
            route = .applicationReceived
        } catch {
            authErrorMessage = error.localizedDescription
            Haptics.warning()
        }

        isBusy = false
    }

    func returnToStart() {
        logout()
    }

    func goToPendingStatus() {
        route = .reviewPending
    }

    func refreshProfileStatus() async {
        guard isAuthenticated, !profile.id.isEmpty else { return }
        isBusy = true
        authErrorMessage = nil
        homeDataErrorMessage = nil

        do {
            profile = try await profileService.fetchProfile(id: profile.id)
            route = resolvedRoute(for: profile)
            selectedHomeTab = defaultHomeTab(for: profile)
            if route == .home {
                await refreshHomeData()
            }
            Haptics.success()
        } catch {
            authErrorMessage = error.localizedDescription
            Haptics.warning()
        }

        isBusy = false
    }

    func startResubmission() {
        authErrorMessage = nil
        authInfoMessage = nil
        homeDataErrorMessage = nil
        route = .onboarding
        Haptics.selection()
    }

    func markCurrentHomeTabSeen() {
        switch selectedHomeTab {
        case .inbox:
            markInboxSeen()
        case .matches:
            markMatchesSeen()
        case .discover, .explore, .profile, .settings, .premium:
            break
        }
    }

    func markInboxSeen() {
        guard !profile.id.isEmpty else { return }
        deliveryState.lastSeenInboxAt = newestIntentTimestamp(in: inboxItems)
        persistDeliveryState()
        refreshUnreadCounts()
    }

    func markMatchesSeen() {
        guard !profile.id.isEmpty else { return }
        for match in matches {
            if let latestActivity = latestActivityTimestampString(for: match) {
                deliveryState.seenMatchActivityByID[match.id] = latestActivity
            }
        }
        persistDeliveryState()
        refreshUnreadCounts()
    }

    func markMatchSeen(matchID: String, activityAt: String?) {
        guard !profile.id.isEmpty else { return }
        let latestActivity = trimTimestamp(activityAt) ?? trimTimestamp(matches.first(where: { $0.id == matchID }).flatMap(latestActivityTimestampString(for:)))
        guard let latestActivity else { return }
        deliveryState.seenMatchActivityByID[matchID] = latestActivity
        persistDeliveryState()
        refreshUnreadCounts()
    }

    func updateInstagramHandle(_ handle: String) async {
        do {
            profile = try await profileService.updatingInstagram(handle: handle, for: profile)
            Haptics.tap()
        } catch {
            authErrorMessage = error.localizedDescription
        }
    }

    func updateVisibility(_ isVisible: Bool) async {
        profile.isVisible = isVisible

        do {
            profile = try await profileService.updateVisibility(isVisible, for: profile)
            Haptics.tap()
        } catch {
            authErrorMessage = error.localizedDescription
        }
    }

    func selectSubscription(_ status: SubscriptionStatus) async {
        do {
            let outcome = try await subscriptionManager.purchase(status: status)
            switch outcome {
            case .purchased(let purchasedStatus):
                await reconcileSubscriptionStatus(purchasedStatus)
                Haptics.success()
            case .pending:
                Haptics.selection()
            case .cancelled:
                break
            }
        } catch {
            subscriptionManager.errorMessage = error.localizedDescription
            Haptics.warning()
        }
    }

    func restorePurchases() async {
        do {
            let restoredStatus = try await subscriptionManager.restorePurchases()
            await reconcileSubscriptionStatus(restoredStatus)
            Haptics.success()
        } catch {
            subscriptionManager.errorMessage = error.localizedDescription
            Haptics.warning()
        }
    }

    func refreshHomeData() async {
        guard isAuthenticated else { return }
        guard !profile.id.isEmpty else { return }
        guard profile.accountStatus == .active else { return }
        if isRefreshingHomeData {
            queuedHomeDataRefresh = true
            return
        }

        isRefreshingHomeData = true
        defer {
            isRefreshingHomeData = false
            if queuedHomeDataRefresh {
                queuedHomeDataRefresh = false
                Task { await refreshHomeData() }
            }
        }

        normalizeHomeTabSelection()
        homeDataErrorMessage = nil
        let previousInbox = inboxItems
        let previousMatches = matches

        do {
            async let fetchedMatches = matchService.fetchMatches(userID: profile.id)

            let nextInbox: [IntentSignal]
            var nextDiscovery = discoveryProfiles
            var nextExplore = exploreSections
            if shouldShowInbox {
                async let fetchedInbox = intentService.fetchInbox(userID: profile.id)
                nextInbox = try await fetchedInbox
                nextDiscovery = []
                nextExplore = []
            } else {
                nextInbox = []
                switch selectedHomeTab {
                case .discover:
                    async let fetchedDiscovery = discoveryService.fetchDiscovery(
                        viewerID: profile.id,
                        radius: selectedDiscoveryRadius
                    )
                    nextDiscovery = try await fetchedDiscovery
                case .explore:
                    async let fetchedExplore = discoveryService.fetchExplore(
                        viewerID: profile.id,
                        radius: selectedDiscoveryRadius
                    )
                    nextExplore = try await fetchedExplore
                case .matches, .profile, .settings, .premium, .inbox:
                    break
                }
            }

            let nextMatches = try await fetchedMatches
            inboxItems = nextInbox
            discoveryProfiles = nextDiscovery
            exploreSections = nextExplore
            matches = nextMatches
            updateDeliveryState(previousInbox: previousInbox, previousMatches: previousMatches)
            homeDataErrorMessage = nil
        } catch {
            homeDataErrorMessage = error.localizedDescription
        }
    }

    func selectDiscoveryRadius(_ radius: DiscoveryRadius) async {
        guard selectedDiscoveryRadius != radius else { return }
        selectedDiscoveryRadius = radius
        DiscoveryRadiusStore.save(radius)
        Haptics.selection()

        guard isAuthenticated, !shouldShowInbox else { return }
        await refreshHomeData()
    }

    func sendIntent(to recipient: UserProfile, message: String?) async {
        guard isAuthenticated else { return }
        isBusy = true
        homeDataErrorMessage = nil

        do {
            _ = try await intentService.sendIntent(from: profile.id, to: recipient.id, message: message)
            discoveryProfiles.removeAll { $0.id == recipient.id }
            Haptics.success()
        } catch {
            homeDataErrorMessage = error.localizedDescription
            Haptics.warning()
        }

        isBusy = false
    }

    func passDiscoveryProfile(_ candidate: UserProfile) async {
        guard isAuthenticated else { return }
        isBusy = true
        homeDataErrorMessage = nil

        do {
            try await discoveryService.passProfile(viewerID: profile.id, candidateID: candidate.id)
            discoveryProfiles.removeAll { $0.id == candidate.id }
            Haptics.selection()
        } catch {
            homeDataErrorMessage = error.localizedDescription
            Haptics.warning()
        }

        isBusy = false
    }

    func respond(to intent: IntentSignal, action: IntentDecisionAction) async {
        isBusy = true

        do {
            _ = try await intentService.respond(intentID: intent.id, action: action)
            inboxItems.removeAll { $0.id == intent.id }
            if action == .accept {
                Haptics.success()
            } else {
                Haptics.selection()
            }
            matches = try await matchService.fetchMatches(userID: profile.id)
            if action == .accept,
               let acceptedMatch = matches.first(where: { $0.originIntentID == intent.id }) {
                markMatchSeen(matchID: acceptedMatch.id, activityAt: acceptedMatch.createdAt)
            } else {
                refreshUnreadCounts()
            }
        } catch {
            authErrorMessage = error.localizedDescription
            Haptics.warning()
        }

        isBusy = false
    }

    func reportUser(
        _ reportedUser: UserProfile,
        category: ReportCategory,
        note: String?,
        matchID: String? = nil,
        intentID: String? = nil
    ) async throws {
        guard isAuthenticated else { return }
        isBusy = true
        defer { isBusy = false }

        try await moderationService.reportUser(
            reporterUserID: profile.id,
            reportedUserID: reportedUser.id,
            category: category,
            note: note?.trimmingCharacters(in: .whitespacesAndNewlines),
            matchID: matchID,
            intentID: intentID
        )
        Haptics.success()
    }

    func blockUser(
        _ blockedUser: UserProfile,
        matchID: String? = nil,
        intentID: String? = nil
    ) async throws {
        guard isAuthenticated else { return }
        isBusy = true
        defer { isBusy = false }

        try await moderationService.blockUser(
            blockerUserID: profile.id,
            blockedUserID: blockedUser.id
        )
        removeBlockedUserFromLocalState(blockedUserID: blockedUser.id, matchID: matchID, intentID: intentID)
        refreshUnreadCounts()
        Haptics.warning()
    }

    func unmatch(_ match: MatchRecord) async throws {
        guard isAuthenticated else { return }
        isBusy = true
        defer { isBusy = false }

        try await moderationService.unmatch(matchID: match.id)
        matches.removeAll { $0.id == match.id }
        refreshUnreadCounts()
        Haptics.selection()
    }

    func uploadPhoto(from data: Data?) -> PhotoItem {
        photoUploadService.makePhotoItem(from: data, count: profile.photoItems.count)
    }

    func updatePhotoItems(_ photoItems: [PhotoItem]) async -> Bool {
        isBusy = true
        authErrorMessage = nil

        do {
            profile = try await profileService.updatePhotoItems(photoItems, for: profile)
            Haptics.success()
            isBusy = false
            return true
        } catch {
            authErrorMessage = error.localizedDescription
            Haptics.warning()
            isBusy = false
            return false
        }
    }

    func updatePersonalization(
        interests: [ProfileInterest],
        favoriteSports: [FavoriteSport],
        favoriteMusicGenre: MusicGenre,
        favoriteArtist: String,
        favoriteBand: String,
        heightCM: Int?,
        educationLevel: EducationLevel,
        jobTitle: String
    ) async -> Bool {
        isBusy = true
        authErrorMessage = nil

        do {
            profile = try await profileService.updatePersonalization(
                interests: interests,
                favoriteSports: favoriteSports,
                favoriteMusicGenre: favoriteMusicGenre,
                favoriteArtist: favoriteArtist,
                favoriteBand: favoriteBand,
                heightCM: heightCM,
                educationLevel: educationLevel,
                jobTitle: jobTitle,
                for: profile
            )
            Haptics.success()
            isBusy = false
            return true
        } catch {
            authErrorMessage = error.localizedDescription
            Haptics.warning()
            isBusy = false
            return false
        }
    }

    func logout() {
        authService.signOut()
        isAuthenticated = false
        session = nil
        route = .landing
        authErrorMessage = nil
        authInfoMessage = nil
        homeDataErrorMessage = nil
        discoveryProfiles = []
        exploreSections = []
        inboxItems = []
        matches = []
        unreadInboxCount = 0
        unreadMatchesCount = 0
        deliveryState = DeliveryStateSnapshot()
        deliveryUserID = ""
        clearDeliveryNotice()
        isAgeBlocked = false
        queuedHomeDataRefresh = false
        isRefreshingHomeData = false
        profile = profileService.makeStarterProfile()
        OnboardingDraftStore.clear()
        Haptics.tap()
    }

    func deleteAccount() async -> Bool {
        isBusy = true
        authErrorMessage = nil

        let currentProfileID = profile.id

        do {
            try await profileService.deleteAccount(for: profile)
            LocalProfileStore.delete(userID: currentProfileID)
            logout()
            Haptics.success()
            isBusy = false
            return true
        } catch {
            authErrorMessage = error.localizedDescription
            Haptics.warning()
            isBusy = false
            return false
        }
    }

    private func applySession(_ envelope: SessionEnvelope) {
        session = envelope.session
        profile = envelope.profile
        isAuthenticated = true
        homeDataErrorMessage = nil
        deliveryUserID = envelope.profile.id
        deliveryState = DeliveryStateStore.load(userID: envelope.profile.id)
        unreadInboxCount = 0
        unreadMatchesCount = 0
        clearDeliveryNotice()
        route = resolvedRoute(for: envelope.profile)
        selectedHomeTab = defaultHomeTab(for: envelope.profile)
    }

    private func reconcileSubscriptionStatus(_ status: SubscriptionStatus) async {
        let previousStatus = profile.subscriptionStatus
        if previousStatus != status {
            profile.subscriptionStatus = status
            LocalProfileStore.save(profile)
        }

        guard isAuthenticated, !profile.id.isEmpty else { return }
        guard previousStatus != status else { return }

        do {
            profile = try await subscriptionService.updating(status: status, for: profile)
            LocalProfileStore.save(profile)
        } catch {
            LocalProfileStore.save(profile)
        }
    }

    private func removeBlockedUserFromLocalState(blockedUserID: String, matchID: String?, intentID: String?) {
        discoveryProfiles.removeAll { $0.id == blockedUserID }
        inboxItems.removeAll {
            $0.id == intentID || $0.fromUserID == blockedUserID || $0.toUserID == blockedUserID
        }
        matches.removeAll {
            $0.id == matchID || $0.otherProfile?.id == blockedUserID
        }
    }

    private func normalizeHomeTabSelection() {
        guard !isHomeTabInvalid(selectedHomeTab, for: profile) else {
            selectedHomeTab = defaultHomeTab(for: profile)
            return
        }
    }

    private func defaultHomeTab(for profile: UserProfile) -> HomeTab {
        profile.gender == .woman ? .inbox : .discover
    }

    private func isHomeTabInvalid(_ tab: HomeTab, for profile: UserProfile) -> Bool {
        switch tab {
        case .discover:
            return profile.gender == .woman
        case .explore:
            return profile.gender == .woman
        case .inbox:
            return profile.gender != .woman
        case .matches, .profile, .settings, .premium:
            return false
        }
    }

    private func resolvedRoute(for profile: UserProfile) -> AppRoute {
        if profile.accountStatus == .suspended {
            return .accountSuspended
        }
        switch profile.reviewStatus {
        case .underReview, .submitted:
            return .reviewPending
        case .rejected:
            return .reviewRejected
        case .approved:
            return .home
        case .instagramRequired:
            return .onboarding
        case .onboardingIncomplete:
            return .onboarding
        case .notStarted:
            return .ageVerification
        }
    }

    private func updateDeliveryState(previousInbox: [IntentSignal], previousMatches: [MatchRecord]) {
        guard deliveryUserID == profile.id, !profile.id.isEmpty else { return }

        if !deliveryState.hasInitialized {
            deliveryState.hasInitialized = true
            markCurrentCollectionsSeenForDeliveryBaseline()
            refreshUnreadCounts()
            persistDeliveryState()
            return
        }

        presentDeliveryNoticeIfNeeded(previousInbox: previousInbox, previousMatches: previousMatches)
        markCurrentHomeTabSeen()
        refreshUnreadCounts()
        persistDeliveryState()
    }

    private func markCurrentCollectionsSeenForDeliveryBaseline() {
        deliveryState.lastSeenInboxAt = newestIntentTimestamp(in: inboxItems)
        for match in matches {
            if let latestActivity = latestActivityTimestampString(for: match) {
                deliveryState.seenMatchActivityByID[match.id] = latestActivity
            }
        }
    }

    private func refreshUnreadCounts() {
        unreadInboxCount = inboxItems.reduce(into: 0) { count, intent in
            guard let createdAt = parseTimestamp(intent.createdAt) else { return }
            guard let lastSeen = parseTimestamp(deliveryState.lastSeenInboxAt) else {
                return
            }
            if createdAt > lastSeen {
                count += 1
            }
        }

        unreadMatchesCount = matches.reduce(into: 0) { count, match in
            guard let latestActivityString = latestActivityTimestampString(for: match),
                  let latestActivity = parseTimestamp(latestActivityString)
            else { return }

            if let seenString = deliveryState.seenMatchActivityByID[match.id],
               let seenDate = parseTimestamp(seenString),
               latestActivity <= seenDate {
                return
            }
            count += 1
        }
    }

    private func presentDeliveryNoticeIfNeeded(previousInbox: [IntentSignal], previousMatches: [MatchRecord]) {
        if shouldShowInbox,
           selectedHomeTab != .inbox,
           inboxItems.contains(where: { item in !previousInbox.contains(where: { $0.id == item.id }) }) {
            showDeliveryNotice(message: L10n.Delivery.inboxNotice.localized, systemImage: "tray.full.fill")
            return
        }

        if selectedHomeTab != .matches,
           matches.contains(where: { item in !previousMatches.contains(where: { $0.id == item.id }) }) {
            showDeliveryNotice(message: L10n.Delivery.matchNotice.localized, systemImage: "person.2.fill")
            return
        }

        guard selectedHomeTab != .matches else { return }

        let previousActivityByMatch = Dictionary(uniqueKeysWithValues: previousMatches.compactMap { match in
            latestActivityTimestampString(for: match).map { (match.id, $0) }
        })
        let hasNewMatchActivity = matches.contains { match in
            guard let latestActivity = latestActivityTimestampString(for: match) else { return false }
            guard let previousActivity = previousActivityByMatch[match.id] else { return false }
            guard let latestDate = parseTimestamp(latestActivity),
                  let previousDate = parseTimestamp(previousActivity) else { return false }
            return latestDate > previousDate
        }

        if hasNewMatchActivity {
            showDeliveryNotice(message: L10n.Delivery.messageNotice.localized, systemImage: "bubble.left.and.bubble.right.fill")
        }
    }

    private func showDeliveryNotice(message: String, systemImage: String) {
        guard !message.isEmpty else { return }
        deliveryNoticeTask?.cancel()
        withAnimation(.spring(response: 0.28, dampingFraction: 0.9)) {
            deliveryNotice = DeliveryNotice(message: message, systemImage: systemImage)
        }

        deliveryNoticeTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(4))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.22)) {
                deliveryNotice = nil
            }
        }
    }

    private func clearDeliveryNotice() {
        deliveryNoticeTask?.cancel()
        deliveryNoticeTask = nil
        deliveryNotice = nil
    }

    private func persistDeliveryState() {
        guard !deliveryUserID.isEmpty else { return }
        DeliveryStateStore.save(deliveryState, userID: deliveryUserID)
    }

    private func newestIntentTimestamp(in intents: [IntentSignal]) -> String? {
        intents
            .compactMap { intent in
                parseTimestamp(intent.createdAt).map { (intent.createdAt, $0) }
            }
            .max(by: { $0.1 < $1.1 })?
            .0
    }

    private func latestActivityTimestampString(for match: MatchRecord) -> String? {
        trimTimestamp(match.lastMessageAt) ?? trimTimestamp(match.createdAt)
    }

    private func trimTimestamp(_ value: String?) -> String? {
        let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? nil : trimmed
    }

    private func parseTimestamp(_ value: String?) -> Date? {
        guard let trimmed = trimTimestamp(value) else { return nil }
        return Self.fractionalTimestampFormatter.date(from: trimmed)
            ?? Self.standardTimestampFormatter.date(from: trimmed)
    }

    private static let fractionalTimestampFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let standardTimestampFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()
}
