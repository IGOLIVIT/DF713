//
//  SettingsViewModel.swift
//  RhythmPace
//

import SwiftUI
import Combine

class SettingsViewModel: ObservableObject {
    @AppStorage("isSoundEnabled") var isSoundEnabled: Bool = true
    
    @Published var showResetConfirmation: Bool = false
    
    func toggleSound() {
        isSoundEnabled.toggle()
    }
    
    func requestReset() {
        showResetConfirmation = true
    }
    
    func confirmReset(gameViewModel: GameViewModel, onboardingViewModel: OnboardingViewModel) {
        gameViewModel.resetGameData()
        onboardingViewModel.resetOnboarding()
        showResetConfirmation = false
    }
}

