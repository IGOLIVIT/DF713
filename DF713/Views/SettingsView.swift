//
//  SettingsView.swift
//  RhythmPace
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel
    @ObservedObject var gameViewModel: GameViewModel
    @ObservedObject var onboardingViewModel: OnboardingViewModel
    @ObservedObject var soundEngine: SoundEngine
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: {
                        soundEngine.playButtonTap()
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.textPrimary)
                            .frame(width: 44, height: 44)
                            .neumorphic()
                    }
                    
                    Spacer()
                    
                    Text("Settings")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.textPrimary)
                    
                    Spacer()
                    
                    // Placeholder for symmetry
                    Color.clear
                        .frame(width: 44, height: 44)
                }
                .padding(.horizontal)
                .padding(.top, 50)
                .padding(.bottom, 20)
                
                // Settings list
                ScrollView {
                    VStack(spacing: 20) {
                        // Audio Section
                        SettingsSection(title: "Audio") {
                            SettingsToggle(
                                title: "Sound Effects",
                                icon: "speaker.wave.2.fill",
                                isOn: $viewModel.isSoundEnabled,
                                soundEngine: soundEngine
                            )
                            .onChange(of: viewModel.isSoundEnabled) { newValue in
                                soundEngine.isSoundEnabled = newValue
                            }
                        }
                        
                        // Gameplay Section
                        SettingsSection(title: "Gameplay") {
                            VStack(spacing: 15) {
                                SettingsToggle(
                                    title: "Haptic Feedback",
                                    icon: "hand.tap.fill",
                                    isOn: $viewModel.isHapticsEnabled,
                                    soundEngine: soundEngine
                                )
                                
                                DifficultyPicker(viewModel: viewModel, soundEngine: soundEngine)
                            }
                        }
                        
                        // Display Section
                        SettingsSection(title: "Display") {
                            SettingsToggle(
                                title: "Show FPS",
                                icon: "gauge",
                                isOn: $viewModel.showFPS,
                                soundEngine: soundEngine
                            )
                        }
                        
                        // Data Section
                        SettingsSection(title: "Data") {
                            Button(action: {
                                soundEngine.playButtonTap()
                                viewModel.requestReset()
                            }) {
                                HStack {
                                    Image(systemName: "arrow.counterclockwise")
                                        .font(.system(size: 20))
                                        .foregroundColor(.red)
                                        .frame(width: 40)
                                    
                                    Text("Reset All Data")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                        .foregroundColor(.red)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.textSecondary)
                                }
                                .padding()
                            }
                            .neumorphic()
                        }
                        
                        // App Info
                        VStack(spacing: 8) {
                            Text("RhythmPace: Harmony Quest")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(.textPrimary)
                            
                            Text("Version 1.0.0")
                                .font(.system(size: 14, weight: .regular, design: .rounded))
                                .foregroundColor(.textSecondary)
                        }
                        .padding(.top, 20)
                        .padding(.bottom, 40)
                    }
                    .padding()
                }
            }
        }
        .navigationBarHidden(true)
        .alert(isPresented: $viewModel.showResetConfirmation) {
            Alert(
                title: Text("Reset All Data"),
                message: Text("This will delete all your progress, scores, and settings. This action cannot be undone."),
                primaryButton: .destructive(Text("Reset")) {
                    viewModel.confirmReset(gameViewModel: gameViewModel, onboardingViewModel: onboardingViewModel)
                },
                secondaryButton: .cancel()
            )
        }
    }
}

struct SettingsSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text(title)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.textPrimary)
                .padding(.horizontal)
            
            content
        }
    }
}

struct SettingsToggle: View {
    let title: String
    let icon: String
    @Binding var isOn: Bool
    let soundEngine: SoundEngine
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.accentYellow)
                .frame(width: 40)
            
            Text(title)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(.textPrimary)
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .toggleStyle(SwitchToggleStyle(tint: .accentGreen))
                .onChange(of: isOn) { _ in
                    soundEngine.playButtonTap()
                }
        }
        .padding()
        .neumorphic()
    }
}

struct DifficultyPicker: View {
    @ObservedObject var viewModel: SettingsViewModel
    let soundEngine: SoundEngine
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 20))
                    .foregroundColor(.accentYellow)
                    .frame(width: 40)
                
                Text("Difficulty")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.textPrimary)
            }
            .padding(.horizontal)
            
            HStack(spacing: 12) {
                ForEach(viewModel.difficultyOptions, id: \.self) { difficulty in
                    Button(action: {
                        soundEngine.playButtonTap()
                        viewModel.changeDifficulty(to: difficulty)
                    }) {
                        Text(difficulty.capitalized)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(viewModel.gameDifficulty == difficulty ? .appBackground : .textPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                viewModel.gameDifficulty == difficulty ? 
                                    Color.accentYellow : Color.clear
                            )
                            .cornerRadius(12)
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical)
        .neumorphic()
    }
}


