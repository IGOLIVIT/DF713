//
//  SoundEngine.swift
//  RhythmPace
//

import AVFoundation
import Foundation
import Combine

class SoundEngine: ObservableObject {
    private var audioEngine: AVAudioEngine
    private var playerNodes: [AVAudioPlayerNode] = []
    private var audioFormat: AVAudioFormat
    
    @Published var isSoundEnabled: Bool = true
    
    init() {
        audioEngine = AVAudioEngine()
        audioFormat = AVAudioFormat(standardFormatWithSampleRate: 44100.0, channels: 2)!
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .default, options: [])
            try audioSession.setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    func playTone(frequency: Double, duration: Double) {
        guard isSoundEnabled else { return }
        
        let sampleRate = 44100.0
        let amplitude = 0.3
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: frameCount) else {
            return
        }
        
        buffer.frameLength = frameCount
        
        let channels = Int(audioFormat.channelCount)
        let floatChannelData = buffer.floatChannelData
        
        for frame in 0..<Int(frameCount) {
            let value = sin(2.0 * .pi * frequency * Double(frame) / sampleRate)
            let sample = Float(value * amplitude)
            
            for channel in 0..<channels {
                floatChannelData?[channel][frame] = sample
            }
        }
        
        let playerNode = AVAudioPlayerNode()
        audioEngine.attach(playerNode)
        audioEngine.connect(playerNode, to: audioEngine.mainMixerNode, format: audioFormat)
        
        if !audioEngine.isRunning {
            do {
                try audioEngine.start()
            } catch {
                print("Failed to start audio engine: \(error)")
                return
            }
        }
        
        playerNode.scheduleBuffer(buffer, at: nil, options: [], completionHandler: { [weak self] in
            DispatchQueue.main.async {
                playerNode.stop()
                self?.audioEngine.detach(playerNode)
            }
        })
        
        playerNode.play()
        playerNodes.append(playerNode)
    }
    
    func playCollectSound() {
        playTone(frequency: 880.0, duration: 0.2)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.playTone(frequency: 1320.0, duration: 0.15)
        }
    }
    
    func playSuccessSound() {
        playTone(frequency: 523.25, duration: 0.2)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            self.playTone(frequency: 659.25, duration: 0.2)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.playTone(frequency: 783.99, duration: 0.3)
        }
    }
    
    func playErrorSound() {
        playTone(frequency: 200.0, duration: 0.15)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.playTone(frequency: 150.0, duration: 0.2)
        }
    }
    
    func playButtonTap() {
        playTone(frequency: 440.0, duration: 0.05)
    }
    
    func playFragment(_ fragment: SoundFragment) {
        guard isSoundEnabled else { return }
        playTone(frequency: fragment.frequency, duration: fragment.duration)
    }
    
    func stopAllSounds() {
        for playerNode in playerNodes {
            playerNode.stop()
        }
        playerNodes.removeAll()
        audioEngine.stop()
    }
}

