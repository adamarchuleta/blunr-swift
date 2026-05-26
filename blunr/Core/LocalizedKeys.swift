import Foundation

enum L10n {
    static let appName: L10nKey = "app.name"
    static let visibleInApp: L10nKey = "visible.in.app"
    static let statusFree: L10nKey = "status.free"
    static let statusPremium: L10nKey = "status.premium"

    enum Common {
        static let back: L10nKey = "common.back"
        static let continueAction: L10nKey = "common.continue"
        static let cancel: L10nKey = "common.cancel"
        static let next: L10nKey = "common.next"
        static let done: L10nKey = "common.done"
        static let close: L10nKey = "common.close"
        static let more: L10nKey = "common.more"
        static let loading: L10nKey = "common.loading"
    }

    enum Location {
        static let selected: L10nKey = "location.selected"
        static let searchPlaceholder: L10nKey = "location.search.placeholder"
        static let searchEmpty: L10nKey = "location.search.empty"
        static let regionCentral: L10nKey = "location.region.central"
        static let regionWest: L10nKey = "location.region.west"
        static let regionSouth: L10nKey = "location.region.south"
        static let regionEast: L10nKey = "location.region.east"
        static let regionNorth: L10nKey = "location.region.north"
    }

    enum CTA {
        static let apply: L10nKey = "cta.apply"
        static let signUp: L10nKey = "cta.signup"
        static let login: L10nKey = "cta.login"
        static let continueAsGuest: L10nKey = "cta.continue.guest"
        static let continueWithPhone: L10nKey = "cta.continue.phone"
        static let continueWithEmail: L10nKey = "cta.continue.email"
        static let continueWithGoogle: L10nKey = "cta.continue.google"
        static let continueWithApple: L10nKey = "cta.continue.apple"
        static let submit: L10nKey = "cta.submit"
        static let logout: L10nKey = "cta.logout"
        static let backToStart: L10nKey = "cta.back.start"
        static let upgrade: L10nKey = "cta.upgrade"
        static let previewHome: L10nKey = "cta.preview.home"
        static let openSettings: L10nKey = "cta.open.settings"
        static let viewPremium: L10nKey = "cta.view.premium"
        static let getPremium: L10nKey = "cta.get.premium"
        static let restorePurchases: L10nKey = "cta.restore.purchases"
        static let reviewStatus: L10nKey = "cta.review.status"
        static let sendIntent: L10nKey = "cta.send.intent"
        static let accept: L10nKey = "cta.accept"
        static let pass: L10nKey = "cta.pass"
        static let shortlist: L10nKey = "cta.shortlist"
        static let report: L10nKey = "cta.report"
        static let block: L10nKey = "cta.block"
        static let unmatch: L10nKey = "cta.unmatch"
        static let useDemoAlex: L10nKey = "cta.demo.alex"
        static let useDemoElin: L10nKey = "cta.demo.elin"
        static let useDemoPhoneAlex: L10nKey = "cta.demo.phone.alex"
        static let useDemoPhoneElin: L10nKey = "cta.demo.phone.elin"
        static let useDemoEmailAlex: L10nKey = "cta.demo.email.alex"
        static let useDemoEmailElin: L10nKey = "cta.demo.email.elin"
        static let skipInstagram: L10nKey = "cta.skip.instagram"
        static let skipForNow: L10nKey = "cta.skip.for.now"
        static let fillDemoProfile: L10nKey = "cta.fill.demo.profile"
    }

    enum Landing {
        static let tagline: L10nKey = "landing.tagline"
        static let subtitle: L10nKey = "landing.subtitle"
        static let eyebrow: L10nKey = "landing.eyebrow"
        static let trustNote: L10nKey = "landing.trust.note"
    }

    enum Auth {
        static let title: L10nKey = "auth.title"
        static let subtitle: L10nKey = "auth.subtitle"
        static let terms: L10nKey = "auth.terms"
        static let orDivider: L10nKey = "auth.or.divider"
        static let emailFallback: L10nKey = "auth.email.fallback"
        static let testingTitle: L10nKey = "auth.testing.title"
        static let testingBody: L10nKey = "auth.testing.body"
    }

    enum Phone {
        static let title: L10nKey = "phone.title"
        static let subtitle: L10nKey = "phone.subtitle"
        static let placeholder: L10nKey = "phone.placeholder"
        static let cta: L10nKey = "phone.cta"
        static let demoHint: L10nKey = "phone.demo.hint"
    }

    enum Email {
        static let title: L10nKey = "email.title"
        static let subtitle: L10nKey = "email.subtitle"
        static let placeholder: L10nKey = "email.placeholder"
        static let passwordPlaceholder: L10nKey = "email.password.placeholder"
        static let cta: L10nKey = "email.cta"
        static let demoHint: L10nKey = "email.demo.hint"
    }

    enum Age {
        static let title: L10nKey = "age.title"
        static let subtitle: L10nKey = "age.subtitle"
        static let confirmAdult: L10nKey = "age.cta.adult"
        static let confirmMinor: L10nKey = "age.cta.minor"
        static let blockedTitle: L10nKey = "age.blocked.title"
        static let blockedBody: L10nKey = "age.blocked.body"
    }

    enum Instagram {
        static let title: L10nKey = "instagram.title"
        static let subtitle: L10nKey = "instagram.subtitle"
        static let placeholder: L10nKey = "instagram.placeholder"
        static let helper: L10nKey = "instagram.helper"
        static let errorEmpty: L10nKey = "instagram.error.empty"
    }

    enum Onboarding {
        static let introEyebrow: L10nKey = "onboarding.intro.eyebrow"
        static let completeTitle: L10nKey = "onboarding.complete.title"
        static let completeBody: L10nKey = "onboarding.complete.body"
        static let completeCTA: L10nKey = "onboarding.complete.cta"
        static let minPhotosHint: L10nKey = "onboarding.photos.minimum"
        static let selectFromLibrary: L10nKey = "onboarding.photos.library"
        static let autosaved: L10nKey = "onboarding.autosaved"
        static let photoCount: L10nKey = "onboarding.photos.count"
        static let photoReady: L10nKey = "onboarding.photos.ready"

        enum Step {
            static let nameTitle: L10nKey = "onboarding.name.title"
            static let nameSubtitle: L10nKey = "onboarding.name.subtitle"
            static let ageTitle: L10nKey = "onboarding.age.title"
            static let ageSubtitle: L10nKey = "onboarding.age.subtitle"
            static let genderTitle: L10nKey = "onboarding.gender.title"
            static let genderSubtitle: L10nKey = "onboarding.gender.subtitle"
            static let locationTitle: L10nKey = "onboarding.location.title"
            static let locationSubtitle: L10nKey = "onboarding.location.subtitle"
            static let interestsTitle: L10nKey = "onboarding.interests.title"
            static let interestsSubtitle: L10nKey = "onboarding.interests.subtitle"
            static let detailsTitle: L10nKey = "onboarding.details.title"
            static let detailsSubtitle: L10nKey = "onboarding.details.subtitle"
            static let bioTitle: L10nKey = "onboarding.bio.title"
            static let bioSubtitle: L10nKey = "onboarding.bio.subtitle"
            static let photosTitle: L10nKey = "onboarding.photos.title"
            static let photosSubtitle: L10nKey = "onboarding.photos.subtitle"
            static let nameShort: L10nKey = "onboarding.step.name.short"
            static let ageShort: L10nKey = "onboarding.step.age.short"
            static let genderShort: L10nKey = "onboarding.step.gender.short"
            static let locationShort: L10nKey = "onboarding.step.location.short"
            static let interestsShort: L10nKey = "onboarding.step.interests.short"
            static let detailsShort: L10nKey = "onboarding.step.details.short"
            static let bioShort: L10nKey = "onboarding.step.bio.short"
            static let photosShort: L10nKey = "onboarding.step.photos.short"
        }

        enum Placeholder {
            static let name: L10nKey = "onboarding.name.placeholder"
            static let age: L10nKey = "onboarding.age.placeholder"
            static let location: L10nKey = "onboarding.location.placeholder"
            static let height: L10nKey = "onboarding.height.placeholder"
            static let jobTitle: L10nKey = "onboarding.job.placeholder"
            static let favoriteArtist: L10nKey = "onboarding.artist.placeholder"
            static let favoriteBand: L10nKey = "onboarding.band.placeholder"
            static let bio: L10nKey = "onboarding.bio.placeholder"
        }

        enum Label {
            static let gender: L10nKey = "onboarding.gender.label"
            static let interestedIn: L10nKey = "onboarding.interested.label"
            static let interests: L10nKey = "onboarding.interests.label"
            static let favoriteSports: L10nKey = "onboarding.sports.label"
            static let favoriteMusic: L10nKey = "onboarding.music.label"
            static let education: L10nKey = "onboarding.education.label"
        }

        enum Hint {
            static let nameNeutral: L10nKey = "onboarding.hint.name.neutral"
            static let nameInvalid: L10nKey = "onboarding.hint.name.invalid"
            static let nameValid: L10nKey = "onboarding.hint.name.valid"
            static let ageNeutral: L10nKey = "onboarding.hint.age.neutral"
            static let ageInvalid: L10nKey = "onboarding.hint.age.invalid"
            static let ageValid: L10nKey = "onboarding.hint.age.valid"
            static let gender: L10nKey = "onboarding.hint.gender"
            static let locationNeutral: L10nKey = "onboarding.hint.location.neutral"
            static let locationInvalid: L10nKey = "onboarding.hint.location.invalid"
            static let locationValid: L10nKey = "onboarding.hint.location.valid"
            static let interestsNeutral: L10nKey = "onboarding.hint.interests.neutral"
            static let interestsInvalid: L10nKey = "onboarding.hint.interests.invalid"
            static let interestsValid: L10nKey = "onboarding.hint.interests.valid"
            static let detailsNeutral: L10nKey = "onboarding.hint.details.neutral"
            static let detailsInvalid: L10nKey = "onboarding.hint.details.invalid"
            static let detailsValid: L10nKey = "onboarding.hint.details.valid"
            static let bioNeutral: L10nKey = "onboarding.hint.bio.neutral"
            static let bioInvalid: L10nKey = "onboarding.hint.bio.invalid"
            static let bioValid: L10nKey = "onboarding.hint.bio.valid"
            static let photosInvalid: L10nKey = "onboarding.hint.photos.invalid"
            static let photosValid: L10nKey = "onboarding.hint.photos.valid"
        }
    }

    enum Review {
        static let pendingTitle: L10nKey = "review.pending.title"
        static let pendingBody: L10nKey = "review.pending.body"
        static let receivedTitle: L10nKey = "review.received.title"
        static let receivedBody: L10nKey = "review.received.body"
        static let calmNote: L10nKey = "review.pending.note"
        static let refreshCTA: L10nKey = "review.refresh.cta"
        static let rejectedTitle: L10nKey = "review.rejected.title"
        static let rejectedBody: L10nKey = "review.rejected.body"
        static let rejectedNoteTitle: L10nKey = "review.rejected.note.title"
        static let rejectedFallbackNote: L10nKey = "review.rejected.note.fallback"
        static let rejectedCTA: L10nKey = "review.rejected.cta"
    }

    enum Account {
        static let suspendedTitle: L10nKey = "account.suspended.title"
        static let suspendedBody: L10nKey = "account.suspended.body"
        static let suspendedNoteTitle: L10nKey = "account.suspended.note.title"
        static let suspendedFallbackNote: L10nKey = "account.suspended.note.fallback"
    }

    enum Home {
        static let title: L10nKey = "home.title"
        static let subtitle: L10nKey = "home.subtitle"
        static let premiumTitle: L10nKey = "home.premium.title"
        static let premiumBody: L10nKey = "home.premium.body"
        static let discoverTitle: L10nKey = "home.discover.title"
        static let discoverBody: L10nKey = "home.discover.body"
        static let profileTitle: L10nKey = "home.profile.title"
        static let matchesTitle: L10nKey = "home.matches.title"
        static let matchesBody: L10nKey = "home.matches.body"
    }

    enum Settings {
        static let title: L10nKey = "settings.title"
        static let profileDetailsTitle: L10nKey = "settings.profile.details.title"
        static let profileDetailsBody: L10nKey = "settings.profile.details.body"
        static let profileDetailsEditorTitle: L10nKey = "settings.profile.details.editor.title"
        static let profileDetailsEditorBody: L10nKey = "settings.profile.details.editor.body"
        static let profileDetailsSave: L10nKey = "settings.profile.details.save"
        static let photosTitle: L10nKey = "settings.photos.title"
        static let photosBody: L10nKey = "settings.photos.body"
        static let instagramTitle: L10nKey = "settings.instagram.title"
        static let visibilityTitle: L10nKey = "settings.visibility.title"
        static let visibilityBody: L10nKey = "settings.visibility.body"
        static let languageTitle: L10nKey = "settings.language.title"
        static let languageBody: L10nKey = "settings.language.body"
        static let languageEnglish: L10nKey = "settings.language.english"
        static let languageSwedish: L10nKey = "settings.language.swedish"
        static let premiumTitle: L10nKey = "settings.premium.title"
        static let premiumBody: L10nKey = "settings.premium.body"
        static let editInstagramTitle: L10nKey = "settings.instagram.edit.title"
        static let editInstagramBody: L10nKey = "settings.instagram.edit.body"
        static let instagramPlaceholder: L10nKey = "settings.instagram.placeholder"
        static let deleteAccountTitle: L10nKey = "settings.delete.account.title"
        static let deleteAccountBody: L10nKey = "settings.delete.account.body"
        static let deleteAccountConfirmation: L10nKey = "settings.delete.account.confirmation"
        static let deleteAccountPendingBody: L10nKey = "settings.delete.account.pending.body"
    }

    enum PhotoEditor {
        static let title: L10nKey = "photo.editor.title"
        static let body: L10nKey = "photo.editor.body"
        static let selected: L10nKey = "photo.editor.selected"
        static let add: L10nKey = "photo.editor.add"
        static let replace: L10nKey = "photo.editor.replace"
        static let remove: L10nKey = "photo.editor.remove"
        static let moveEarlier: L10nKey = "photo.editor.move.earlier"
        static let moveLater: L10nKey = "photo.editor.move.later"
        static let makePrimary: L10nKey = "photo.editor.make.primary"
        static let minimum: L10nKey = "photo.editor.minimum"
        static let ready: L10nKey = "photo.editor.ready"
        static let selectionHint: L10nKey = "photo.editor.selection.hint"
        static let primaryHint: L10nKey = "photo.editor.primary.hint"
        static let save: L10nKey = "photo.editor.save"
    }

    enum Premium {
        static let title: L10nKey = "premium.title"
        static let subtitle: L10nKey = "premium.subtitle"
        static let activeBadge: L10nKey = "premium.active.badge"
        static let currentPlan: L10nKey = "premium.current.plan"
        static let monthly: L10nKey = "premium.plan.monthly"
        static let yearly: L10nKey = "premium.plan.yearly"
        static let yearlyBadge: L10nKey = "premium.plan.yearly.badge"
        static let monthlyPrice: L10nKey = "premium.plan.monthly.price"
        static let yearlyPrice: L10nKey = "premium.plan.yearly.price"
        static let featureInterestLimitTitle: L10nKey = "premium.feature.interests.title"
        static let featureInterestLimitBody: L10nKey = "premium.feature.interests.body"
        static let featureSupportTitle: L10nKey = "premium.feature.support.title"
        static let featureSupportBody: L10nKey = "premium.feature.support.body"
        static let featureSortingTitle: L10nKey = "premium.feature.sorting.title"
        static let featureSortingBody: L10nKey = "premium.feature.sorting.body"
        static let featureFiltersTitle: L10nKey = "premium.feature.filters.title"
        static let featureFiltersBody: L10nKey = "premium.feature.filters.body"
        static let featureShortlistTitle: L10nKey = "premium.feature.shortlist.title"
        static let featureShortlistBody: L10nKey = "premium.feature.shortlist.body"
        static let featurePriorityTitle: L10nKey = "premium.feature.priority.title"
        static let featurePriorityBody: L10nKey = "premium.feature.priority.body"
        static let purchaseSuccess: L10nKey = "premium.purchase.success"
        static let purchasePending: L10nKey = "premium.purchase.pending"
        static let purchaseFailed: L10nKey = "premium.purchase.failed"
        static let productsUnavailable: L10nKey = "premium.products.unavailable"
        static let restoreSuccess: L10nKey = "premium.restore.success"
        static let restoreEmpty: L10nKey = "premium.restore.empty"
        static let disclaimer: L10nKey = "premium.disclaimer"
        static let legalTerms: L10nKey = "premium.legal.terms"
        static let legalPrivacy: L10nKey = "premium.legal.privacy"
    }

    enum Tabs {
        static let discover: L10nKey = "tab.discover"
        static let explore: L10nKey = "tab.explore"
        static let inbox: L10nKey = "tab.inbox"
        static let matches: L10nKey = "tab.matches"
        static let profile: L10nKey = "tab.profile"
        static let settings: L10nKey = "tab.settings"
        static let premium: L10nKey = "tab.premium"
    }

    enum Discover {
        static let title: L10nKey = "discover.title"
        static let subtitle: L10nKey = "discover.subtitle"
        static let basedIn: L10nKey = "discover.based.in"
        static let radiusTitle: L10nKey = "discover.radius.title"
        static let radiusSameCity: L10nKey = "discover.radius.samecity"
        static let radiusNearby: L10nKey = "discover.radius.nearby"
        static let radiusAnywhere: L10nKey = "discover.radius.anywhere"
        static let availableNow: L10nKey = "discover.available"
        static let emptyTitle: L10nKey = "discover.empty.title"
        static let emptyBody: L10nKey = "discover.empty.body"
        static let emptySameCityBody: L10nKey = "discover.empty.samecity.body"
        static let emptyNearbyBody: L10nKey = "discover.empty.nearby.body"
        static let detailTitle: L10nKey = "discover.detail.title"
        static let detailBody: L10nKey = "discover.detail.body"
        static let notePlaceholder: L10nKey = "discover.note.placeholder"
        static let reasonSameCity: L10nKey = "discover.reason.samecity"
        static let reasonNearby: L10nKey = "discover.reason.nearby"
        static let reasonNew: L10nKey = "discover.reason.new"
    }

    enum Explore {
        static let title: L10nKey = "explore.title"
        static let subtitle: L10nKey = "explore.subtitle"
        static let basedIn: L10nKey = "explore.based.in"
        static let radiusTitle: L10nKey = "explore.radius.title"
        static let emptyTitle: L10nKey = "explore.empty.title"
        static let emptyBody: L10nKey = "explore.empty.body"
        static let sectionSportsTitle: L10nKey = "explore.section.sports.title"
        static let sectionSportsBody: L10nKey = "explore.section.sports.body"
        static let sectionDegreeTitle: L10nKey = "explore.section.degree.title"
        static let sectionDegreeBody: L10nKey = "explore.section.degree.body"
        static let sectionMusicTitle: L10nKey = "explore.section.music.title"
        static let sectionMusicBody: L10nKey = "explore.section.music.body"
        static let sectionTravelTitle: L10nKey = "explore.section.travel.title"
        static let sectionTravelBody: L10nKey = "explore.section.travel.body"
        static let sectionCreativeTitle: L10nKey = "explore.section.creative.title"
        static let sectionCreativeBody: L10nKey = "explore.section.creative.body"
        static let sectionSocialTitle: L10nKey = "explore.section.social.title"
        static let sectionSocialBody: L10nKey = "explore.section.social.body"
    }

    enum Inbox {
        static let title: L10nKey = "inbox.title"
        static let subtitle: L10nKey = "inbox.subtitle"
        static let emptyTitle: L10nKey = "inbox.empty.title"
        static let emptyBody: L10nKey = "inbox.empty.body"
        static let noteTitle: L10nKey = "inbox.note.title"
        static let detailTitle: L10nKey = "inbox.detail.title"
        static let shortlistBody: L10nKey = "inbox.shortlist.body"
    }

    enum Matches {
        static let title: L10nKey = "matches.title"
        static let subtitle: L10nKey = "matches.subtitle"
        static let emptyTitle: L10nKey = "matches.empty.title"
        static let emptyBody: L10nKey = "matches.empty.body"
        static let placeholder: L10nKey = "matches.placeholder"
        static let openConversation: L10nKey = "matches.open.conversation"
        static let conversationTitle: L10nKey = "matches.conversation.title"
        static let conversationEmptyTitle: L10nKey = "matches.conversation.empty.title"
        static let conversationEmptyBody: L10nKey = "matches.conversation.empty.body"
        static let composerPlaceholder: L10nKey = "matches.composer.placeholder"
        static let send: L10nKey = "matches.send"
        static let noMessagesPreview: L10nKey = "matches.preview.empty"
        static let actionsTitle: L10nKey = "matches.actions.title"
        static let attachmentImageReady: L10nKey = "matches.attachment.image.ready"
        static let attachmentVideoReady: L10nKey = "matches.attachment.video.ready"
        static let attachmentTapRemove: L10nKey = "matches.attachment.tap.remove"
        static let attachmentVideoPlay: L10nKey = "matches.attachment.video.play"
        static let attachmentImageSent: L10nKey = "matches.attachment.image.sent"
        static let attachmentVideoSent: L10nKey = "matches.attachment.video.sent"
    }

    enum Delivery {
        static let inboxNotice: L10nKey = "delivery.notice.inbox"
        static let matchNotice: L10nKey = "delivery.notice.match"
        static let messageNotice: L10nKey = "delivery.notice.message"
    }

    enum Moderation {
        static let reportTitle: L10nKey = "moderation.report.title"
        static let reportBody: L10nKey = "moderation.report.body"
        static let categoryTitle: L10nKey = "moderation.category.title"
        static let noteTitle: L10nKey = "moderation.note.title"
        static let notePlaceholder: L10nKey = "moderation.note.placeholder"
        static let blockTitle: L10nKey = "moderation.block.title"
        static let blockBody: L10nKey = "moderation.block.body"
        static let unmatchTitle: L10nKey = "moderation.unmatch.title"
        static let unmatchBody: L10nKey = "moderation.unmatch.body"
        static let fakeProfile: L10nKey = "moderation.reason.fake"
        static let harassment: L10nKey = "moderation.reason.harassment"
        static let inappropriateContent: L10nKey = "moderation.reason.inappropriate"
        static let spam: L10nKey = "moderation.reason.spam"
        static let underage: L10nKey = "moderation.reason.underage"
        static let other: L10nKey = "moderation.reason.other"
    }

    enum Intent {
        static let statusSubmitted: L10nKey = "intent.status.submitted"
        static let statusSeen: L10nKey = "intent.status.seen"
        static let statusShortlisted: L10nKey = "intent.status.shortlisted"
        static let statusAccepted: L10nKey = "intent.status.accepted"
        static let statusPassed: L10nKey = "intent.status.passed"
        static let statusExpired: L10nKey = "intent.status.expired"
    }

    enum Gender {
        static let man: L10nKey = "gender.man"
        static let woman: L10nKey = "gender.woman"
        static let nonBinary: L10nKey = "gender.nonbinary"
    }

    enum Interest {
        static let men: L10nKey = "interest.men"
        static let women: L10nKey = "interest.women"
        static let everyone: L10nKey = "interest.everyone"
    }

    enum Status {
        static let notStarted: L10nKey = "review.status.notstarted"
        static let instagramRequired: L10nKey = "review.status.instagram"
        static let onboardingIncomplete: L10nKey = "review.status.incomplete"
        static let submitted: L10nKey = "review.status.submitted"
        static let underReview: L10nKey = "review.status.underreview"
        static let approved: L10nKey = "review.status.approved"
        static let rejected: L10nKey = "review.status.rejected"
    }
}
