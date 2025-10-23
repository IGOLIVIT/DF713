//
//  ProfileView.swift
//  RhythmPace
//

import SwiftUI

struct ProfileView: View {
    @ObservedObject var gameViewModel: GameViewModel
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
                    
                    Text("Profile")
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
                
                ScrollView {
                    VStack(spacing: 25) {
                        // Profile Header
                        VStack(spacing: 15) {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 80))
                                .foregroundColor(.accentYellow)
                                .padding(30)
                                .neumorphic()
                            
                            Text(gameViewModel.userProfile.username)
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(.textPrimary)
                            
                            Text("Member since \(formattedDate(gameViewModel.userProfile.createdDate))")
                                .font(.system(size: 14, weight: .regular, design: .rounded))
                                .foregroundColor(.textSecondary)
                        }
                        .padding(.top, 20)
                        
                        // Stats Section
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Statistics")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundColor(.textPrimary)
                                .padding(.horizontal)
                            
                            VStack(spacing: 15) {
                                StatRow(
                                    icon: "star.fill",
                                    label: "Total Score",
                                    value: "\(gameViewModel.userProfile.totalScore)",
                                    color: .accentYellow
                                )
                                
                                StatRow(
                                    icon: "checkmark.circle.fill",
                                    label: "Levels Completed",
                                    value: "\(gameViewModel.userProfile.levelsCompleted)",
                                    color: .accentGreen
                                )
                                
                                StatRow(
                                    icon: "music.note.list",
                                    label: "Sound Fragments",
                                    value: "\(gameViewModel.userProfile.soundFragmentsCollected)/\(gameViewModel.userProfile.totalSoundFragments)",
                                    color: .accentYellow
                                )
                            }
                            .padding()
                            .neumorphic()
                        }
                        
                        // Collection Progress
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Collection Progress")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundColor(.textPrimary)
                                .padding(.horizontal)
                            
                            VStack(spacing: 12) {
                                HStack {
                                    Text("\(Int(gameViewModel.userProfile.collectionProgress * 100))%")
                                        .font(.system(size: 24, weight: .bold, design: .rounded))
                                        .foregroundColor(.accentYellow)
                                    
                                    Spacer()
                                }
                                
                                GeometryReader { geometry in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.white.opacity(0.1))
                                            .frame(height: 20)
                                        
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [.accentYellow, .accentGreen]),
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                )
                                            )
                                            .frame(width: geometry.size.width * CGFloat(gameViewModel.userProfile.collectionProgress), height: 20)
                                    }
                                }
                                .frame(height: 20)
                            }
                            .padding()
                            .neumorphic()
                        }
                        
                        // Achievements Section
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Achievements")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundColor(.textPrimary)
                                .padding(.horizontal)
                            
                            VStack(spacing: 15) {
                                ForEach(gameViewModel.userProfile.achievements) { achievement in
                                    AchievementCard(achievement: achievement)
                                }
                            }
                        }
                    }
                    .padding()
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

struct StatRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
                .frame(width: 50, height: 50)
                .neumorphic()
            
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.textSecondary)
                
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.textPrimary)
            }
            
            Spacer()
        }
    }
}

struct AchievementCard: View {
    let achievement: Achievement
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: achievement.icon)
                .font(.system(size: 28))
                .foregroundColor(achievement.isUnlocked ? .accentYellow : .textSecondary)
                .frame(width: 60, height: 60)
                .neumorphic()
            
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(achievement.isUnlocked ? .textPrimary : .textSecondary)
                
                Text(achievement.description)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(.textSecondary)
                    .lineLimit(2)
                
                if achievement.isUnlocked, let date = achievement.unlockedDate {
                    Text("Unlocked \(formatDate(date))")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.accentGreen)
                }
            }
            
            Spacer()
            
            if achievement.isUnlocked {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.accentGreen)
                    .font(.system(size: 24))
            } else {
                Image(systemName: "lock.fill")
                    .foregroundColor(.textSecondary)
                    .font(.system(size: 20))
            }
        }
        .padding()
        .neumorphic()
        .opacity(achievement.isUnlocked ? 1.0 : 0.6)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}


