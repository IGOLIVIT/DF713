//
//  OnboardingView.swift
//  RhythmPace
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @ObservedObject var soundEngine: SoundEngine
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Progress indicator
                HStack(spacing: 8) {
                    ForEach(0..<viewModel.totalSteps, id: \.self) { step in
                        Circle()
                            .fill(step <= viewModel.currentStep ? Color.accentYellow : Color.white.opacity(0.3))
                            .frame(width: 10, height: 10)
                    }
                }
                .padding(.top, 50)
                
                Spacer()
                
                // Content based on current step
                Group {
                    switch viewModel.currentStep {
                    case 0:
                        WelcomeStep()
                    case 1:
                        TutorialStep(soundEngine: soundEngine)
                    case 2:
                        PracticeStep(viewModel: viewModel, soundEngine: soundEngine)
                    default:
                        WelcomeStep()
                    }
                }
                
                Spacer()
                
                // Navigation buttons
                HStack(spacing: 20) {
                    if viewModel.currentStep > 0 {
                        Button(action: {
                            soundEngine.playButtonTap()
                            viewModel.previousStep()
                        }) {
                            Text("Back")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(.textPrimary)
                                .frame(width: 120, height: 50)
                        }
                        .neumorphic()
                    }
                    
                    Button(action: {
                        soundEngine.playButtonTap()
                        viewModel.nextStep()
                    }) {
                        Text(viewModel.currentStep == viewModel.totalSteps - 1 ? "Start" : "Next")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(.appBackground)
                            .frame(width: 120, height: 50)
                            .background(Color.accentYellow)
                            .cornerRadius(16)
                    }
                    .shadow(color: Color.accentYellow.opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .padding(.bottom, 50)
            }
        }
    }
}

struct WelcomeStep: View {
    var body: some View {
        VStack(spacing: 25) {
            Image(systemName: "music.note.list")
                .font(.system(size: 80))
                .foregroundColor(.accentYellow)
                .padding(40)
                .neumorphic()
            
            Text("Welcome to")
                .font(.system(size: 24, weight: .medium, design: .rounded))
                .foregroundColor(.textSecondary)
            
            Text("RhythmPace")
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .foregroundColor(.textPrimary)
            
            Text("Harmony Quest")
                .font(.system(size: 28, weight: .semibold, design: .rounded))
                .foregroundColor(.accentGreen)
            
            Text("Navigate through enchanting musical landscapes and collect unique sound fragments with rhythm-based gameplay.")
                .font(.system(size: 16, weight: .regular, design: .rounded))
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .padding(.top, 10)
        }
    }
}

struct TutorialStep: View {
    @ObservedObject var soundEngine: SoundEngine
    
    var body: some View {
        VStack(spacing: 25) {
            Text("How to Play")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.textPrimary)
            
            VStack(spacing: 20) {
                TutorialItem(
                    icon: "hand.tap.fill",
                    title: "Tap in Rhythm",
                    description: "Tap sound fragments as they reach the target zone",
                    color: .accentYellow
                )
                
                TutorialItem(
                    icon: "bolt.fill",
                    title: "Build Combos",
                    description: "Hit consecutive notes to increase your multiplier",
                    color: .accentGreen
                )
                
                TutorialItem(
                    icon: "star.fill",
                    title: "Collect Fragments",
                    description: "Gather unique sounds to complete each level",
                    color: .accentYellow
                )
            }
            .padding(.horizontal, 30)
        }
    }
}

struct TutorialItem: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(color)
                .frame(width: 60, height: 60)
                .neumorphic()
            
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(.textPrimary)
                
                Text(description)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
        }
        .padding()
        .neumorphic()
    }
}

struct PracticeStep: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @ObservedObject var soundEngine: SoundEngine
    @State private var movingCircleOffset: CGFloat = -200
    
    var body: some View {
        VStack(spacing: 25) {
            Text("Practice Time!")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.textPrimary)
            
            Text("Tap the circle when it reaches the target")
                .font(.system(size: 16, weight: .regular, design: .rounded))
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            // Practice area
            ZStack {
                // Target zone
                Circle()
                    .strokeBorder(Color.accentGreen, lineWidth: 3)
                    .frame(width: 80, height: 80)
                
                // Moving circle
                Circle()
                    .fill(Color.accentYellow)
                    .frame(width: 60, height: 60)
                    .offset(y: movingCircleOffset)
            }
            .frame(height: 300)
            .onAppear {
                startPracticeAnimation()
            }
            .onTapGesture {
                if abs(movingCircleOffset) < 40 {
                    soundEngine.playCollectSound()
                    viewModel.recordTutorialTap(at: .zero)
                } else {
                    soundEngine.playErrorSound()
                }
            }
            
            Text("Score: \(viewModel.tutorialScore)")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.accentYellow)
                .padding()
                .neumorphic()
        }
    }
    
    private func startPracticeAnimation() {
        withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
            movingCircleOffset = 200
        }
    }
}


