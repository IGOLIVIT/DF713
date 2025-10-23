//
//  OnboardingViewModel.swift
//  RhythmPace
//

import SwiftUI
import Combine

class OnboardingViewModel: ObservableObject {
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    @AppStorage("currentOnboardingStep") var currentStep: Int = 0
    
    @Published var tutorialTaps: [TapPoint] = []
    @Published var tutorialScore: Int = 0
    
    let totalSteps = 3
    
    struct TapPoint: Identifiable {
        let id = UUID()
        let position: CGPoint
        let timestamp: Date
    }
    
    func nextStep() {
        if currentStep < totalSteps - 1 {
            currentStep += 1
        } else {
            completeOnboarding()
        }
    }
    
    func previousStep() {
        if currentStep > 0 {
            currentStep -= 1
        }
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        currentStep = 0
    }
    
    func resetOnboarding() {
        hasCompletedOnboarding = false
        currentStep = 0
        tutorialTaps = []
        tutorialScore = 0
    }
    
    func recordTutorialTap(at position: CGPoint) {
        let tap = TapPoint(position: position, timestamp: Date())
        tutorialTaps.append(tap)
        tutorialScore += 10
    }
}

