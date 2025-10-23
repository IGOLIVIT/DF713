//
//  UserProfile.swift
//  RhythmPace
//

import Foundation

struct UserProfile: Codable {
    var username: String
    var totalScore: Int
    var levelsCompleted: Int
    var soundFragmentsCollected: Int
    var totalSoundFragments: Int
    var achievements: [Achievement]
    var createdDate: Date
    
    init(username: String = "Player", totalScore: Int = 0, levelsCompleted: Int = 0, soundFragmentsCollected: Int = 0, totalSoundFragments: Int = 0, achievements: [Achievement] = [], createdDate: Date = Date()) {
        self.username = username
        self.totalScore = totalScore
        self.levelsCompleted = levelsCompleted
        self.soundFragmentsCollected = soundFragmentsCollected
        self.totalSoundFragments = totalSoundFragments
        self.achievements = achievements
        self.createdDate = createdDate
    }
    
    var collectionProgress: Double {
        guard totalSoundFragments > 0 else { return 0 }
        return Double(soundFragmentsCollected) / Double(totalSoundFragments)
    }
}

struct Achievement: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let icon: String
    var isUnlocked: Bool
    var unlockedDate: Date?
    
    init(id: UUID = UUID(), title: String, description: String, icon: String, isUnlocked: Bool = false, unlockedDate: Date? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.icon = icon
        self.isUnlocked = isUnlocked
        self.unlockedDate = unlockedDate
    }
}

extension Achievement {
    static let allAchievements: [Achievement] = [
        Achievement(title: "First Steps", description: "Complete your first level", icon: "star.fill"),
        Achievement(title: "Rhythm Master", description: "Complete all levels", icon: "crown.fill"),
        Achievement(title: "Collector", description: "Collect 10 sound fragments", icon: "music.note.list"),
        Achievement(title: "Perfect Score", description: "Get a perfect score on any level", icon: "sparkles"),
        Achievement(title: "Persistent Player", description: "Play 5 days in a row", icon: "calendar")
    ]
}


