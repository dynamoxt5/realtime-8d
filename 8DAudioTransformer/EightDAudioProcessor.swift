//
//  EightDAudioProcessor.swift
//  8DAudioTransformer
//
//  Advanced 8D audio processing with HRTF and spatial effects
//

import Foundation
import AVFoundation
import Accelerate

class AdvancedEightDAudioProcessor {
    
    // 8D Audio Parameters
    private var rotationAngle: Float = 0.0
    private let rotationSpeed: Float = 0.5 // Radians per second
    private var lastProcessTime: TimeInterval = 0
    
    // HRTF Filter Coefficients (simplified)
    private var leftFilter: [Float] = []
    private var rightFilter: [Float] = []
    
    // Ring buffers for delay effects
    private var leftDelayBuffer: [Float] = Array(repeating: 0, count: 44100)
    private var rightDelayBuffer: [Float] = Array(repeating: 0, count: 44100)
    private var writeIndex = 0
    
    // Reverb parameters
    private var reverbBuffer: [Float] = Array(repeating: 0, count: 88200)
    private var reverbIndex = 0
    
    init() {
        setupHRTFFilters()
    }
    
    private func setupHRTFFilters() {
        // Simplified HRTF filter coefficients
        // In production, use measured HRTF data from databases like CIPIC
        leftFilter = [1.0, -0.5, 0.3, -0.2, 0.1]
        rightFilter = [1.0, -0.4, 0.25, -0.15, 0.08]
    }
    
    func process(buffer: AVAudioPCMBuffer, currentTime: TimeInterval) -> AVAudioPCMBuffer {
        guard let channelData = buffer.floatChannelData else { return buffer }
        
        let frameCount = Int(buffer.frameLength)
        let sampleRate = buffer.format.sampleRate
        
        // Calculate time delta for rotation
        let deltaTime = currentTime - lastProcessTime
        lastProcessTime = currentTime
        
        // Update rotation angle for 8D effect
        rotationAngle += rotationSpeed * Float(deltaTime)
        if rotationAngle > .pi * 2 {
            rotationAngle -= .pi * 2
        }
        
        // Process each channel
        let leftChannel = channelData[0]
        let rightChannel = channelData[1]
        
        // Apply 8D spatialization
        for i in 0..<frameCount {
            let sampleIndex = writeIndex + i
            let bufferIndex = sampleIndex % leftDelayBuffer.count
            
            // Get original samples
            var leftSample = leftChannel[i]
            var rightSample = rightChannel[i]
            
            // Calculate panning based on rotation angle
            let panPosition = sin(rotationAngle + Float(i) / Float(sampleRate) * rotationSpeed)
            
            // Apply HRTF-based panning
            let leftGain = cos((panPosition + 1) * .pi / 4)
            let rightGain = sin((panPosition + 1) * .pi / 4)
            
            // Cross-mix channels for spatial effect
            let processedLeft = leftSample * leftGain + rightSample * (1 - rightGain)
            let processedRight = rightSample * rightGain + leftSample * (1 - leftGain)
            
            // Apply delay for depth (Haas effect)
            let delaySamples = Int(20 + panPosition * 10) // 0.5-1ms delay
            let delayedLeftIndex = (bufferIndex - delaySamples + leftDelayBuffer.count) % leftDelayBuffer.count
            let delayedRightIndex = (bufferIndex - delaySamples + rightDelayBuffer.count) % rightDelayBuffer.count
            
            // Store in delay buffer
            leftDelayBuffer[bufferIndex] = processedLeft
            rightDelayBuffer[bufferIndex] = processedRight
            
            // Read delayed signal
            let delayedLeft = leftDelayBuffer[delayedLeftIndex] * 0.3
            let delayedRight = rightDelayBuffer[delayedRightIndex] * 0.3
            
            // Apply simple reverb
            let reverbAmount: Float = 0.2
            let currentReverb = reverbBuffer[reverbIndex % reverbBuffer.count]
            let newReverb = (processedLeft + processedRight) * 0.5 * reverbAmount + currentReverb * 0.7
            reverbBuffer[reverbIndex % reverbBuffer.count] = newReverb
            
            // Write output with spatialization
            leftChannel[i] = processedLeft * 0.7 + delayedLeft + newReverb
            rightChannel[i] = processedRight * 0.7 + delayedRight + newReverb
            
            // Prevent clipping
            leftChannel[i] = max(-1.0, min(1.0, leftChannel[i]))
            rightChannel[i] = max(-1.0, min(1.0, rightChannel[i]))
        }
        
        writeIndex = (writeIndex + frameCount) % leftDelayBuffer.count
        reverbIndex = (reverbIndex + frameCount) % reverbBuffer.count
        
        return buffer
    }
    
    func reset() {
        rotationAngle = 0.0
        leftDelayBuffer.removeAll(keepingCapacity: true)
        rightDelayBuffer.removeAll(keepingCapacity: true)
        leftDelayBuffer = Array(repeating: 0, count: 44100)
        rightDelayBuffer = Array(repeating: 0, count: 44100)
        writeIndex = 0
    }
}
