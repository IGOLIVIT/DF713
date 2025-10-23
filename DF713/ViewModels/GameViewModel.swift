//
//  GameViewModel.swift
//  RhythmPace
//

import SwiftUI
import Combine

class GameViewModel: ObservableObject {
    @Published var levels: [GameLevel] = []
    @Published var currentLevel: GameLevel?
    @Published var currentScore: Int = 0
    @Published var comboMultiplier: Int = 1
    @Published var isGameActive: Bool = false
    @Published var gameTime: Double = 0
    @Published var activeFragments: [ActiveFragment] = []
    @Published var userProfile: UserProfile
    
    private var timer: Timer?
    private var beatTimer: Timer?
    private let soundEngine: SoundEngine
    private var cancellables = Set<AnyCancellable>()
    
    struct ActiveFragment: Identifiable {
        let id = UUID()
        let fragment: SoundFragment
        var position: CGFloat
        let targetBeatTime: Double
        var isHit: Bool = false
        let lane: Int // 0, 1, 2, 3 - четыре дорожки
    }
    
    init(soundEngine: SoundEngine) {
        self.soundEngine = soundEngine
        self.userProfile = UserProfile()
        self.levels = GameLevel.sampleLevels
        loadGameData()
    }
    
    func startLevel(_ level: GameLevel) {
        currentLevel = level
        currentScore = 0
        comboMultiplier = 1
        gameTime = 0
        activeFragments = []
        isGameActive = true
        
        startGameLoop(bpm: level.bpm)
    }
    
    private func startGameLoop(bpm: Int) {
        let beatInterval = 60.0 / Double(bpm)
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { [weak self] _ in
            self?.updateGame()
        }
        
        beatTimer = Timer.scheduledTimer(withTimeInterval: beatInterval, repeats: true) { [weak self] _ in
            self?.spawnFragment()
        }
    }
    
    private func updateGame() {
        gameTime += 0.016
        
        for index in activeFragments.indices {
            activeFragments[index].position += 0.5
        }
        
        activeFragments.removeAll { $0.position > 100 }
    }
    
    private func spawnFragment() {
        guard let level = currentLevel else { return }
        
        let randomFragment = level.soundFragments.randomElement() ?? level.soundFragments[0]
        let randomLane = Int.random(in: 0...3) // Случайная дорожка из 4
        
        let activeFragment = ActiveFragment(
            fragment: randomFragment,
            position: -10,
            targetBeatTime: gameTime,
            lane: randomLane
        )
        
        activeFragments.append(activeFragment)
    }
    
    func tapFragment(at index: Int, inLane lane: Int) {
        guard index < activeFragments.count else { return }
        
        let fragment = activeFragments[index]
        
        // Проверяем что попали в правильную дорожку
        guard fragment.lane == lane else {
            comboMultiplier = 1
            soundEngine.playErrorSound()
            return
        }
        
        let position = fragment.position
        
        // Check if tap is within acceptable range (40-60 is the target zone)
        if position >= 35 && position <= 65 {
            let accuracy = 1.0 - abs(50.0 - position) / 15.0
            let points = Int(100.0 * accuracy * Double(comboMultiplier))
            
            currentScore += points
            comboMultiplier = min(comboMultiplier + 1, 10)
            
            soundEngine.playFragment(fragment.fragment)
            activeFragments[index].isHit = true
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.activeFragments.removeAll { $0.id == fragment.id }
            }
            
            updateCollectedFragments(fragment.fragment)
        } else {
            comboMultiplier = 1
            soundEngine.playErrorSound()
        }
    }
    
    func endGame() {
        isGameActive = false
        timer?.invalidate()
        beatTimer?.invalidate()
        timer = nil
        beatTimer = nil
        
        guard var level = currentLevel else { return }
        
        if currentScore > level.highScore {
            level.highScore = currentScore
        }
        
        if currentScore >= level.targetScore && !level.isCompleted {
            level.isCompleted = true
            unlockNextLevel(after: level.levelNumber)
            soundEngine.playSuccessSound()
            
            userProfile.levelsCompleted += 1
            checkAchievements()
        }
        
        userProfile.totalScore += currentScore
        
        if let index = levels.firstIndex(where: { $0.id == level.id }) {
            levels[index] = level
        }
        
        saveGameData()
    }
    
    private func unlockNextLevel(after levelNumber: Int) {
        if let nextIndex = levels.firstIndex(where: { $0.levelNumber == levelNumber + 1 }) {
            levels[nextIndex].isUnlocked = true
        }
    }
    
    private func updateCollectedFragments(_ fragment: SoundFragment) {
        // Track unique sound fragments collected
        userProfile.soundFragmentsCollected += 1
    }
    
    private func checkAchievements() {
        for index in userProfile.achievements.indices {
            if !userProfile.achievements[index].isUnlocked {
                let achievement = userProfile.achievements[index]
                
                switch achievement.title {
                case "First Steps":
                    if userProfile.levelsCompleted >= 1 {
                        userProfile.achievements[index].isUnlocked = true
                        userProfile.achievements[index].unlockedDate = Date()
                    }
                case "Rhythm Master":
                    if userProfile.levelsCompleted >= levels.count {
                        userProfile.achievements[index].isUnlocked = true
                        userProfile.achievements[index].unlockedDate = Date()
                    }
                case "Collector":
                    if userProfile.soundFragmentsCollected >= 10 {
                        userProfile.achievements[index].isUnlocked = true
                        userProfile.achievements[index].unlockedDate = Date()
                    }
                default:
                    break
                }
            }
        }
    }
    
    func resetGameData() {
        levels = GameLevel.sampleLevels
        userProfile = UserProfile(achievements: Achievement.allAchievements)
        currentScore = 0
        comboMultiplier = 1
        saveGameData()
    }
    
    private func saveGameData() {
        if let encoded = try? JSONEncoder().encode(levels) {
            UserDefaults.standard.set(encoded, forKey: "gameLevels")
        }
        if let encoded = try? JSONEncoder().encode(userProfile) {
            UserDefaults.standard.set(encoded, forKey: "userProfile")
        }
    }
    
    private func loadGameData() {
        if let data = UserDefaults.standard.data(forKey: "gameLevels"),
           let decoded = try? JSONDecoder().decode([GameLevel].self, from: data) {
            levels = decoded
        }
        
        if let data = UserDefaults.standard.data(forKey: "userProfile"),
           let decoded = try? JSONDecoder().decode(UserProfile.self, from: data) {
            userProfile = decoded
        } else {
            userProfile.achievements = Achievement.allAchievements
            userProfile.totalSoundFragments = levels.reduce(0) { $0 + $1.soundFragments.count }
        }
    }
}


