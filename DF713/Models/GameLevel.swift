//
//  GameLevel.swift
//  RhythmPace
//

import Foundation

struct GameLevel: Identifiable, Codable {
    let id: UUID
    let levelNumber: Int
    let name: String
    let difficulty: Difficulty
    let targetScore: Int
    let soundFragments: [SoundFragment]
    let bpm: Int
    var isUnlocked: Bool
    var isCompleted: Bool
    var highScore: Int
    
    enum Difficulty: String, Codable {
        case easy = "Easy"
        case medium = "Medium"
        case hard = "Hard"
    }
    
    init(id: UUID = UUID(), levelNumber: Int, name: String, difficulty: Difficulty, targetScore: Int, soundFragments: [SoundFragment], bpm: Int, isUnlocked: Bool = false, isCompleted: Bool = false, highScore: Int = 0) {
        self.id = id
        self.levelNumber = levelNumber
        self.name = name
        self.difficulty = difficulty
        self.targetScore = targetScore
        self.soundFragments = soundFragments
        self.bpm = bpm
        self.isUnlocked = isUnlocked
        self.isCompleted = isCompleted
        self.highScore = highScore
    }
}

extension GameLevel {
    static let sampleLevels: [GameLevel] = [
        GameLevel(
            levelNumber: 1,
            name: "Awakening Melody",
            difficulty: .easy,
            targetScore: 100,
            soundFragments: Array(SoundFragment.sampleFragments.prefix(2)),
            bpm: 70,
            isUnlocked: true
        ),
        GameLevel(
            levelNumber: 2,
            name: "Rhythm Valley",
            difficulty: .easy,
            targetScore: 200,
            soundFragments: Array(SoundFragment.sampleFragments.prefix(3)),
            bpm: 80,
            isUnlocked: false
        ),
        GameLevel(
            levelNumber: 3,
            name: "Harmonic Forest",
            difficulty: .easy,
            targetScore: 300,
            soundFragments: Array(SoundFragment.sampleFragments.prefix(3)),
            bpm: 90,
            isUnlocked: false
        ),
        GameLevel(
            levelNumber: 4,
            name: "Beat Mountain",
            difficulty: .medium,
            targetScore: 450,
            soundFragments: Array(SoundFragment.sampleFragments.prefix(4)),
            bpm: 100,
            isUnlocked: false
        ),
        GameLevel(
            levelNumber: 5,
            name: "Tempo Hills",
            difficulty: .medium,
            targetScore: 600,
            soundFragments: Array(SoundFragment.sampleFragments.prefix(4)),
            bpm: 110,
            isUnlocked: false
        ),
        GameLevel(
            levelNumber: 6,
            name: "Rhythm Canyon",
            difficulty: .medium,
            targetScore: 800,
            soundFragments: Array(SoundFragment.sampleFragments),
            bpm: 120,
            isUnlocked: false
        ),
        GameLevel(
            levelNumber: 7,
            name: "Symphony Peak",
            difficulty: .hard,
            targetScore: 1000,
            soundFragments: Array(SoundFragment.sampleFragments),
            bpm: 130,
            isUnlocked: false
        ),
        GameLevel(
            levelNumber: 8,
            name: "Crescendo Storm",
            difficulty: .hard,
            targetScore: 1300,
            soundFragments: Array(SoundFragment.sampleFragments),
            bpm: 140,
            isUnlocked: false
        ),
        GameLevel(
            levelNumber: 9,
            name: "Harmony Chaos",
            difficulty: .hard,
            targetScore: 1600,
            soundFragments: Array(SoundFragment.sampleFragments),
            bpm: 150,
            isUnlocked: false
        ),
        GameLevel(
            levelNumber: 10,
            name: "Master's Finale",
            difficulty: .hard,
            targetScore: 2000,
            soundFragments: Array(SoundFragment.sampleFragments),
            bpm: 160,
            isUnlocked: false
        )
    ]
}


