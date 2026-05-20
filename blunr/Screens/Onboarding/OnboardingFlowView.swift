import PhotosUI
import SwiftUI

struct OnboardingFlowView: View {
    @EnvironmentObject private var appState: AppState
    @State private var currentStep = 0
    @State private var answers = OnboardingAnswer()
    @State private var showCompletion = false
    @State private var didLoadDraft = false
    @State private var showAutosavePulse = false

    private let totalSteps = 8

    var body: some View {
        ZStack {
            BlunrBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    HStack {
                        if currentStep > 0 && !showCompletion {
                            Button {
                                withAnimation(.easeInOut(duration: 0.25)) {
                                    currentStep -= 1
                                }
                                Haptics.selection()
                            } label: {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(BlunrTheme.textPrimary)
                                    .padding(14)
                                    .background(Circle().fill(Color.white.opacity(0.06)))
                            }
                            .buttonStyle(.plain)
                        }

                        Spacer()
                    }
                    .padding(.top, 10)

                    Text(L10n.Onboarding.introEyebrow)
                        .font(BlunrTheme.bodyFont(12, weight: .semibold))
                        .foregroundStyle(BlunrTheme.blush)
                        .tracking(2)

                    HStack(spacing: 12) {
                        Text(currentStepTitle)
                            .font(BlunrTheme.bodyFont(14, weight: .semibold))
                            .foregroundStyle(BlunrTheme.textSecondary)
                            .contentTransition(.opacity)

                        Spacer()

                        if !showCompletion {
                            Button {
                                applyDemoProfile()
                            } label: {
                                Text(L10n.CTA.fillDemoProfile)
                                    .font(BlunrTheme.bodyFont(12, weight: .semibold))
                                    .foregroundStyle(BlunrTheme.blush)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Capsule().fill(Color.white.opacity(0.05)))
                                    .overlay(Capsule().stroke(Color.white.opacity(0.08), lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }

                        Label {
                            Text(L10n.Onboarding.autosaved)
                                .font(BlunrTheme.bodyFont(12, weight: .medium))
                        } icon: {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 12, weight: .bold))
                        }
                        .foregroundStyle(showAutosavePulse ? BlunrTheme.success : BlunrTheme.textMuted)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color.white.opacity(0.05)))
                        .overlay(Capsule().stroke(Color.white.opacity(0.08), lineWidth: 1))
                        .scaleEffect(showAutosavePulse ? 1.02 : 1)
                        .animation(.spring(response: 0.3, dampingFraction: 0.78), value: showAutosavePulse)
                    }

                    ProgressPill(current: showCompletion ? totalSteps : currentStep + 1, total: totalSteps)

                    Group {
                        if showCompletion {
                            OnboardingCompleteView {
                                Task {
                                    OnboardingDraftStore.clear()
                                    await appState.completeOnboarding(answers)
                                }
                            }
                        } else {
                            currentStepView
                                .id(currentStep)
                                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .move(edge: .leading).combined(with: .opacity)))
                        }
                    }

                    if !showCompletion {
                        PrimaryButton(title: currentStep == totalSteps - 1 ? L10n.Common.continueAction : L10n.Common.next, isDisabled: !canContinue) {
                            advance()
                        }
                    }
                }
                .padding(24)
                .padding(.bottom, 24)
            }
        }
        .onAppear {
            guard !didLoadDraft else { return }
            restoreDraft()
            didLoadDraft = true
        }
        .onChange(of: answers) { _, newValue in
            let sanitizedAge = String(newValue.age.filter(\.isNumber).prefix(2))
            if answers.age != sanitizedAge {
                answers.age = sanitizedAge
            }
            let sanitizedHeight = String(newValue.heightCM.filter(\.isNumber).prefix(3))
            if answers.heightCM != sanitizedHeight {
                answers.heightCM = sanitizedHeight
            }
            if let city = newValue.selectedCity, answers.location != city.displayName {
                answers.location = city.displayName
            }
            persistDraft()
        }
        .onChange(of: currentStep) { _, _ in
            persistDraft()
            Haptics.selection()
        }
        .onChange(of: showCompletion) { _, _ in
            persistDraft()
            if showCompletion {
                Haptics.soft()
            }
        }
        .animation(.spring(response: 0.42, dampingFraction: 0.88), value: currentStep)
    }

    @ViewBuilder
    private var currentStepView: some View {
        switch currentStep {
        case 0:
            NameStepView(name: $answers.displayName, note: nameNote, noteTone: nameTone)
        case 1:
            AgeStepView(age: $answers.age, note: ageNote, noteTone: ageTone)
        case 2:
            GenderInterestStepView(gender: $answers.gender, interestedIn: $answers.interestedIn, note: L10n.Onboarding.Hint.gender)
        case 3:
            LocationStepView(location: $answers.location, note: locationNote, noteTone: locationTone)
        case 4:
            InterestsStepView(
                interests: $answers.interests,
                favoriteSports: $answers.favoriteSports,
                favoriteMusicGenre: $answers.favoriteMusicGenre,
                favoriteArtist: $answers.favoriteArtist,
                favoriteBand: $answers.favoriteBand,
                note: interestsNote,
                noteTone: interestsTone,
                countText: "\(answers.interestCount)/3"
            )
        case 5:
            ProfileDetailsStepView(
                heightCM: $answers.heightCM,
                educationLevel: $answers.educationLevel,
                jobTitle: $answers.jobTitle,
                note: profileDetailsNote,
                noteTone: profileDetailsTone,
                onSkip: advance
            )
        case 6:
            BioStepView(
                bio: $answers.bio,
                note: bioNote,
                noteTone: bioTone,
                countText: "\(answers.bioCharacterCount)/16"
            )
        default:
            PhotoUploadStepView(photoItems: $answers.photoItems)
                .environmentObject(appState)
        }
    }

    private var canContinue: Bool {
        switch currentStep {
        case 0:
            return answers.isNameValid
        case 1:
            return answers.isAgeValid
        case 2:
            return true
        case 3:
            return answers.isLocationValid
        case 4:
            return answers.isInterestsValid
        case 5:
            return answers.isProfileDetailsValid
        case 6:
            return answers.isBioValid
        default:
            return answers.hasMinimumPhotos
        }
    }

    private func advance() {
        withAnimation(.spring(response: 0.42, dampingFraction: 0.92)) {
            if currentStep == totalSteps - 1 {
                showCompletion = true
                Haptics.success()
            } else {
                currentStep += 1
                Haptics.soft()
            }
        }
    }

    private func restoreDraft() {
        if let draft = OnboardingDraftStore.load() {
            currentStep = min(max(draft.currentStep, 0), totalSteps - 1)
            answers = draft.answers.normalized()
            showCompletion = draft.showCompletion
            return
        }

        answers.displayName = appState.profile.displayName
        answers.age = appState.profile.age == 0 ? "" : String(appState.profile.age)
        answers.gender = appState.profile.gender
        answers.interestedIn = appState.profile.interestedIn
        answers.location = SwedenCity.canonicalName(for: appState.profile.location)
        answers.interests = appState.profile.interests
        answers.favoriteSports = appState.profile.favoriteSports
        answers.favoriteMusicGenre = appState.profile.favoriteMusicGenre
        answers.favoriteArtist = appState.profile.favoriteArtist
        answers.favoriteBand = appState.profile.favoriteBand
        answers.heightCM = appState.profile.heightCM.map(String.init) ?? ""
        answers.educationLevel = appState.profile.educationLevel
        answers.jobTitle = appState.profile.jobTitle
        answers.bio = appState.profile.bio
        answers.photoItems = appState.profile.photoItems
    }

    private func persistDraft() {
        OnboardingDraftStore.save(
            OnboardingDraftSnapshot(
                currentStep: currentStep,
                answers: answers,
                showCompletion: showCompletion
            )
        )

        showAutosavePulse = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            showAutosavePulse = false
        }
    }

    private var currentStepTitle: L10nKey {
        switch currentStep {
        case 0:
            return L10n.Onboarding.Step.nameShort
        case 1:
            return L10n.Onboarding.Step.ageShort
        case 2:
            return L10n.Onboarding.Step.genderShort
        case 3:
            return L10n.Onboarding.Step.locationShort
        case 4:
            return L10n.Onboarding.Step.interestsShort
        case 5:
            return L10n.Onboarding.Step.detailsShort
        case 6:
            return L10n.Onboarding.Step.bioShort
        default:
            return L10n.Onboarding.Step.photosShort
        }
    }

    private var nameNote: L10nKey {
        if answers.trimmedDisplayName.isEmpty {
            return L10n.Onboarding.Hint.nameNeutral
        }
        return answers.isNameValid ? L10n.Onboarding.Hint.nameValid : L10n.Onboarding.Hint.nameInvalid
    }

    private var nameTone: ValidationTone {
        if answers.trimmedDisplayName.isEmpty { return .neutral }
        return answers.isNameValid ? .success : .warning
    }

    private var ageNote: L10nKey {
        if answers.age.isEmpty {
            return L10n.Onboarding.Hint.ageNeutral
        }
        return answers.isAgeValid ? L10n.Onboarding.Hint.ageValid : L10n.Onboarding.Hint.ageInvalid
    }

    private var ageTone: ValidationTone {
        if answers.age.isEmpty { return .neutral }
        return answers.isAgeValid ? .success : .warning
    }

    private var locationNote: L10nKey {
        if answers.trimmedLocation.isEmpty {
            return L10n.Onboarding.Hint.locationNeutral
        }
        return answers.isLocationValid ? L10n.Onboarding.Hint.locationValid : L10n.Onboarding.Hint.locationInvalid
    }

    private var locationTone: ValidationTone {
        if answers.trimmedLocation.isEmpty { return .neutral }
        return answers.isLocationValid ? .success : .warning
    }

    private var interestsNote: L10nKey {
        answers.interests.isEmpty ? L10n.Onboarding.Hint.interestsNeutral : (answers.isInterestsValid ? L10n.Onboarding.Hint.interestsValid : L10n.Onboarding.Hint.interestsInvalid)
    }

    private var interestsTone: ValidationTone {
        if answers.interests.isEmpty { return .neutral }
        return answers.isInterestsValid ? .success : .warning
    }

    private var profileDetailsNote: L10nKey {
        if answers.heightCM.isEmpty && answers.trimmedJobTitle.isEmpty && answers.educationLevel == .unspecified {
            return L10n.Onboarding.Hint.detailsNeutral
        }
        return answers.isProfileDetailsValid ? L10n.Onboarding.Hint.detailsValid : L10n.Onboarding.Hint.detailsInvalid
    }

    private var profileDetailsTone: ValidationTone {
        if answers.heightCM.isEmpty && answers.trimmedJobTitle.isEmpty && answers.educationLevel == .unspecified {
            return .neutral
        }
        return answers.isProfileDetailsValid ? .success : .warning
    }

    private var bioNote: L10nKey {
        if answers.trimmedBio.isEmpty {
            return L10n.Onboarding.Hint.bioNeutral
        }
        return answers.isBioValid ? L10n.Onboarding.Hint.bioValid : L10n.Onboarding.Hint.bioInvalid
    }

    private var bioTone: ValidationTone {
        if answers.trimmedBio.isEmpty { return .neutral }
        return answers.isBioValid ? .success : .warning
    }

    private func applyDemoProfile() {
        withAnimation(.spring(response: 0.42, dampingFraction: 0.9)) {
            answers = MockData.demoOnboardingAnswers.normalized()
            currentStep = totalSteps - 1
        }
        Haptics.success()
    }
}

#Preview {
    OnboardingFlowView()
        .environmentObject(AppState())
}
