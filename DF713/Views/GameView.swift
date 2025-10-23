//
//  GameView.swift
//  RhythmPace
//

import SwiftUI

struct GameView: View {
    @ObservedObject var viewModel: GameViewModel
    @ObservedObject var soundEngine: SoundEngine
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            
            if let level = viewModel.currentLevel {
                if viewModel.isGameActive {
                    ActiveGameView(viewModel: viewModel, soundEngine: soundEngine, level: level)
                } else {
                    GameResultView(viewModel: viewModel, soundEngine: soundEngine, level: level, presentationMode: presentationMode)
                }
            } else {
                LevelSelectionView(viewModel: viewModel, soundEngine: soundEngine)
            }
        }
        .navigationBarHidden(true)
    }
}

struct LevelSelectionView: View {
    @ObservedObject var viewModel: GameViewModel
    @ObservedObject var soundEngine: SoundEngine
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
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
                
                Text("Select Level")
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
            
            // Levels list
            ScrollView {
                VStack(spacing: 20) {
                    ForEach(viewModel.levels) { level in
                        LevelCard(level: level, viewModel: viewModel, soundEngine: soundEngine)
                    }
                }
                .padding()
            }
        }
    }
}

struct LevelCard: View {
    let level: GameLevel
    @ObservedObject var viewModel: GameViewModel
    @ObservedObject var soundEngine: SoundEngine
    
    var body: some View {
        Button(action: {
            if level.isUnlocked {
                soundEngine.playButtonTap()
                viewModel.startLevel(level)
            }
        }) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Level \(level.levelNumber)")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.accentYellow)
                    
                    Spacer()
                    
                    if level.isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.accentGreen)
                    }
                    
                    if !level.isUnlocked {
                        Image(systemName: "lock.fill")
                            .foregroundColor(.textSecondary)
                    }
                }
                
                Text(level.name)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(level.isUnlocked ? .textPrimary : .textSecondary)
                
                HStack {
                    Label("\(level.bpm) BPM", systemImage: "metronome")
                    Spacer()
                    Label(level.difficulty.rawValue, systemImage: "star.fill")
                }
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.textSecondary)
                
                if level.highScore > 0 {
                    HStack {
                        Text("High Score:")
                            .foregroundColor(.textSecondary)
                        Text("\(level.highScore)")
                            .foregroundColor(.accentYellow)
                    }
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .neumorphic()
        .opacity(level.isUnlocked ? 1.0 : 0.5)
        .disabled(!level.isUnlocked)
    }
}

struct ActiveGameView: View {
    @ObservedObject var viewModel: GameViewModel
    @ObservedObject var soundEngine: SoundEngine
    let level: GameLevel
    
    var body: some View {
        VStack(spacing: 0) {
            // Game header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Score")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.textSecondary)
                    Text("\(viewModel.currentScore)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.accentYellow)
                }
                .padding()
                .neumorphic()
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text("Combo")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.textSecondary)
                    Text("x\(viewModel.comboMultiplier)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.accentGreen)
                }
                .padding()
                .neumorphic()
                
                Spacer()
                
                Button(action: {
                    soundEngine.playButtonTap()
                    viewModel.endGame()
                }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.textPrimary)
                        .frame(width: 50, height: 50)
                }
                .neumorphic()
            }
            .padding(.horizontal)
            .padding(.top, 50)
            
            Spacer()
            
            // Game area
            ZStack {
                // Target zone
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(Color.accentGreen, lineWidth: 4)
                    .frame(height: 100)
                    .padding(.horizontal, 40)
                
                // Active fragments
                ForEach(Array(viewModel.activeFragments.enumerated()), id: \.element.id) { index, fragment in
                    FragmentView(fragment: fragment)
                        .offset(y: calculateYOffset(for: fragment.position))
                        .onTapGesture {
                            viewModel.tapFragment(at: index)
                        }
                }
            }
            .frame(height: 500)
            
            Spacer()
            
            // Level info
            VStack(spacing: 8) {
                Text(level.name)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.textPrimary)
                
                Text("Target: \(level.targetScore)")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.textSecondary)
            }
            .padding()
            .neumorphic()
            .padding(.bottom, 40)
        }
    }
    
    private func calculateYOffset(for position: CGFloat) -> CGFloat {
        return (position - 50) * 4
    }
}

struct FragmentView: View {
    let fragment: GameViewModel.ActiveFragment
    
    var body: some View {
        Circle()
            .fill(fragment.fragment.color == "yellow" ? Color.accentYellow : Color.accentGreen)
            .frame(width: 60, height: 60)
            .overlay(
                Image(systemName: "music.note")
                    .foregroundColor(.appBackground)
                    .font(.system(size: 24, weight: .bold))
            )
            .shadow(color: (fragment.fragment.color == "yellow" ? Color.accentYellow : Color.accentGreen).opacity(0.5), radius: 10)
            .scaleEffect(fragment.isHit ? 1.3 : 1.0)
            .opacity(fragment.isHit ? 0.5 : 1.0)
    }
}

struct GameResultView: View {
    @ObservedObject var viewModel: GameViewModel
    @ObservedObject var soundEngine: SoundEngine
    let level: GameLevel
    let presentationMode: Binding<PresentationMode>
    
    private var passed: Bool {
        viewModel.currentScore >= level.targetScore
    }
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: passed ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 100))
                .foregroundColor(passed ? .accentGreen : .red)
                .padding(40)
                .neumorphic()
            
            Text(passed ? "Level Complete!" : "Try Again")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.textPrimary)
            
            VStack(spacing: 15) {
                ResultRow(label: "Score", value: "\(viewModel.currentScore)")
                ResultRow(label: "Target", value: "\(level.targetScore)")
                ResultRow(label: "High Score", value: "\(level.highScore)")
            }
            .padding()
            .neumorphic()
            
            Spacer()
            
            HStack(spacing: 20) {
                Button(action: {
                    soundEngine.playButtonTap()
                    viewModel.currentLevel = nil
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Text("Back")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(.textPrimary)
                        .frame(width: 140, height: 50)
                }
                .neumorphic()
                
                Button(action: {
                    soundEngine.playButtonTap()
                    viewModel.startLevel(level)
                }) {
                    Text("Retry")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(.appBackground)
                        .frame(width: 140, height: 50)
                        .background(Color.accentYellow)
                        .cornerRadius(16)
                }
                .shadow(color: Color.accentYellow.opacity(0.3), radius: 10, x: 0, y: 5)
            }
            .padding(.bottom, 50)
        }
        .padding()
    }
}

struct ResultRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundColor(.textSecondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.accentYellow)
        }
    }
}


