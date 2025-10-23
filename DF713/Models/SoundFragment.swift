//
//  SoundFragment.swift
//  RhythmPace
//

import Foundation

struct SoundFragment: Identifiable, Codable {
    let id: UUID
    let name: String
    let frequency: Double
    let duration: Double
    let beatPattern: [Double]
    let color: String
    var isCollected: Bool
    
    init(id: UUID = UUID(), name: String, frequency: Double, duration: Double, beatPattern: [Double], color: String, isCollected: Bool = false) {
        self.id = id
        self.name = name
        self.frequency = frequency
        self.duration = duration
        self.beatPattern = beatPattern
        self.color = color
        self.isCollected = isCollected
    }
}

extension SoundFragment {
    static let sampleFragments: [SoundFragment] = [
        SoundFragment(name: "Echo Wave", frequency: 440.0, duration: 0.5, beatPattern: [0.0, 0.25, 0.5, 0.75], color: "yellow"),
        SoundFragment(name: "Bass Pulse", frequency: 220.0, duration: 0.8, beatPattern: [0.0, 0.4, 0.8], color: "green"),
        SoundFragment(name: "Harmony Chime", frequency: 880.0, duration: 0.3, beatPattern: [0.0, 0.15, 0.3, 0.45], color: "yellow"),
        SoundFragment(name: "Rhythm Kick", frequency: 110.0, duration: 0.6, beatPattern: [0.0, 0.3, 0.6], color: "green"),
        SoundFragment(name: "Melody Crystal", frequency: 660.0, duration: 0.4, beatPattern: [0.0, 0.2, 0.4], color: "yellow")
    ]
}


