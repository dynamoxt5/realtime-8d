//
//  AudioCaptureManager.swift
//  8DAudioTransformer
//
//  Manages audio capture from specific applications using CoreAudio
//

import Foundation
import CoreAudio
import AVFoundation

class AudioCaptureManager {
    
    static let shared = AudioCaptureManager()
    
    private var capturedDevices: [AudioDeviceID] = []
    private var ioProcID: AudioStreamBasicDescription?
    private var isCapturing = false
    
    typealias AudioDataHandler = (AVAudioPCMBuffer, String) -> Void
    private var audioHandlers: [String: AudioDataHandler] = [:]
    
    private init() {}
    
    func startCapture(for bundleID: String, handler: @escaping AudioDataHandler) {
        audioHandlers[bundleID] = handler
        
        if !isCapturing {
            setupAudioCapture()
        }
    }
    
    func stopCapture(for bundleID: String) {
        audioHandlers.removeValue(forKey: bundleID)
        
        if audioHandlers.isEmpty {
            teardownAudioCapture()
        }
    }
    
    private func setupAudioCapture() {
        // Get the default output device
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        
        var deviceID: AudioDeviceID = kAudioObjectUnknown
        var size = UInt32(MemoryLayout<AudioDeviceID>.size)
        
        let result = AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            0,
            nil,
            &size,
            &deviceID
        )
        
        guard result == noErr else {
            print("Failed to get default output device: \(result)")
            return
        }
        
        // Create an AudioUnit for capturing output
        // Note: This requires special permissions and may need a kernel extension
        // or Screen Recording permission on modern macOS
        
        isCapturing = true
        print("Audio capture started")
    }
    
    private func teardownAudioCapture() {
        // Cleanup audio resources
        isCapturing = false
        print("Audio capture stopped")
    }
    
    func getRunningAudioApps() -> [AppInfo] {
        var apps: [AppInfo] = []
        
        // Use NSWorkspace to get running applications
        let workspace = NSWorkspace.shared
        let runningApps = workspace.runningApplications.filter { app in
            app.activationPolicy == .regular
        }
        
        for app in runningApps {
            guard let bundleID = app.bundleIdentifier,
                  let appName = app.localizedName else { continue }
            
            // Check if app has audio sessions
            if hasAudioSessions(pid: app.processIdentifier) {
                apps.append(AppInfo(
                    id: bundleID,
                    name: appName,
                    bundleID: bundleID,
                    pid: app.processIdentifier,
                    isPlaying: true
                ))
            }
        }
        
        return apps
    }
    
    private func hasAudioSessions(pid: Int32) -> Bool {
        // Query CoreAudio for active audio streams from this process
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        
        var size: UInt32 = 0
        let result = AudioObjectGetPropertyDataSize(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            0,
            nil,
            &size
        )
        
        guard result == noErr else { return false }
        
        let deviceCount = Int(size) / MemoryLayout<AudioDeviceID>.stride
        var devices = [AudioDeviceID](repeating: 0, count: deviceCount)
        
        let getResult = AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            0,
            nil,
            &size,
            &devices
        )
        
        guard getResult == noErr else { return false }
        
        // Check each device for streams from our target PID
        for deviceID in devices {
            if checkDeviceForPID(deviceID: deviceID, pid: pid) {
                return true
            }
        }
        
        return false
    }
    
    private func checkDeviceForPID(deviceID: AudioDeviceID, pid: Int32) -> Bool {
        // In a real implementation, you would check the device's stream info
        // for the owning process ID. This is simplified.
        
        // Note: Modern macOS restricts access to this information
        // You may need to use alternative methods like:
        // - Screen Recording API with audio capture
        // - Audio Capture Extension (requires approval)
        // - Virtual audio device routing
        
        return true // Simplified for demo
    }
}

struct AppInfo: Identifiable, Equatable {
    let id: String
    let name: String
    let bundleID: String
    let pid: Int32
    var isPlaying: Bool
}
