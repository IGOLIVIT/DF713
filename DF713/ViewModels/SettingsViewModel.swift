//
//  SettingsViewModel.swift
//  RhythmPace
//

import SwiftUI
import Combine

class SettingsViewModel: ObservableObject {
    @AppStorage("isSoundEnabled") var isSoundEnabled: Bool = true
    @AppStorage("isHapticsEnabled") var isHapticsEnabled: Bool = true
    @AppStorage("gameDifficulty") var gameDifficulty: String = "medium"
    @AppStorage("showFPS") var showFPS: Bool = false
    
    @Published var showResetConfirmation: Bool = false
    
    let difficultyOptions = ["easy", "medium", "hard"]
    
    func toggleSound() {
        isSoundEnabled.toggle()
    }
    
    func toggleHaptics() {
        isHapticsEnabled.toggle()
    }
    
    func changeDifficulty(to difficulty: String) {
        gameDifficulty = difficulty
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

