//
//  main.swift
//  8DAudioTransformer
//
//  Created to transform audio from selected apps into 8D audio in real-time
//

import Cocoa
import CoreAudio
import AVFoundation
import AudioToolbox

@main
class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var menu: NSMenu?
    var audioEngine: AudioEngine?
    var activeApps: [AppInfo] = []
    var selectedApps: Set<String> = []
    var timer: Timer?
    
    struct AppInfo: Identifiable {
        let id: String
        let name: String
        let bundleID: String
        let pid: Int32
        var isPlaying: Bool
    }
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenuBar()
        startMonitoring()
    }
    
    func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            button.title = "🎧 8D"
            button.action = #selector(showMenu)
        }
        
        menu = NSMenu()
        updateMenu()
    }
    
    @objc func showMenu() {
        updateMenu()
        statusItem?.menu = menu
        statusItem?.button?.performClick(nil)
    }
    
    func updateMenu() {
        menu?.removeAllItems()
        
        let headerItem = NSMenuItem(title: "Select Apps for 8D Audio", action: nil, keyEquivalent: "")
        headerItem.isEnabled = false
        menu?.addItem(headerItem)
        
        menu?.addItem(NSMenuItem.separator())
        
        if activeApps.isEmpty {
            let noAppsItem = NSMenuItem(title: "No audio apps detected", action: nil, keyEquivalent: "")
            noAppsItem.isEnabled = false
            menu?.addItem(noAppsItem)
        } else {
            for app in activeApps {
                let item = NSMenuItem(title: "\(app.name) \(app.isPlaying ? "▶️" : "⏸️")", 
                                     action: #selector(toggleApp(_:)), 
                                     keyEquivalent: "")
                item.tag = app.pid
                item.state = selectedApps.contains(app.bundleID) ? .on : .off
                item.representedObject = app.bundleID
                menu?.addItem(item)
            }
        }
        
        menu?.addItem(NSMenuItem.separator())
        
        let quitItem = NSMenuItem(title: "Quit 8D Audio Transformer", action: #selector(quitApp), keyEquivalent: "q")
        menu?.addItem(quitItem)
    }
    
    @objc func toggleApp(_ sender: NSMenuItem) {
        guard let bundleID = sender.representedObject as? String else { return }
        
        if selectedApps.contains(bundleID) {
            selectedApps.remove(bundleID)
            audioEngine?.stopProcessing(for: bundleID)
        } else {
            selectedApps.insert(bundleID)
            audioEngine?.startProcessing(for: bundleID)
        }
        
        updateMenu()
    }
    
    @objc func quitApp() {
        audioEngine?.stop()
        NSApp.terminate(nil)
    }
    
    func startMonitoring() {
        timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.detectAudioApps()
        }
        
        audioEngine = AudioEngine()
        audioEngine?.start()
    }
    
    func detectAudioApps() {
        var newApps: [AppInfo] = []
        
        let workspace = NSWorkspace.shared
        let runningApps = workspace.runningApplications.filter { app in
            app.activationPolicy == .regular && 
            !app.bundleIdentifier?.starts(with: "com.apple.") ?? false
        }
        
        for app in runningApps {
            guard let bundleID = app.bundleIdentifier,
                  let appName = app.localizedName else { continue }
            
            // Check if app is playing audio (simplified check)
            let isPlaying = isAppPlayingAudio(pid: app.processIdentifier)
            
            if isPlaying {
                newApps.append(AppInfo(
                    id: bundleID,
                    name: appName,
                    bundleID: bundleID,
                    pid: app.processIdentifier,
                    isPlaying: isPlaying
                ))
            }
        }
        
        // Update only if there's a change
        if newApps.count != activeApps.count || 
           !newApps.elementsEqual(activeApps, by: { $0.id == $1.id }) {
            activeApps = newApps
            
            // Remove selected apps that are no longer playing
            let activeBundleIDs = Set(activeApps.map { $0.bundleID })
            selectedApps.formIntersection(activeBundleIDs)
        }
    }
    
    func isAppPlayingAudio(pid: Int32) -> Bool {
        // Simplified detection - in production, use CoreAudio to check actual audio streams
        // This checks if the app has any audio output sessions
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
        
        if result != noErr {
            return false
        }
        
        let deviceCount = Int(size) / MemoryLayout<AudioDeviceID>.stride
        
        // For now, assume apps with regular activation policy might play audio
        // In production, you'd enumerate devices and check their stream info
        return true
    }
}

class AudioEngine {
    private var engine: AVAudioEngine!
    private var processingNodes: [String: AVAudioNode] = [:]
    private var inputNodes: [String: AVAudioInputNode] = [:]
    
    func start() {
        engine = AVAudioEngine()
        engine.prepare()
        try? engine.start()
    }
    
    func stop() {
        engine.stop()
        processingNodes.removeAll()
        inputNodes.removeAll()
    }
    
    func startProcessing(for bundleID: String) {
        // Create 8D audio processor for this app
        let processor = EightDAudioProcessor()
        processingNodes[bundleID] = processor.node
        
        // In production, you'd need to:
        // 1. Use Audio Capture Extension or Screen Recording API
        // 2. Route specific app audio through the processor
        // 3. Apply 8D spatialization effects
        print("Starting 8D processing for: \(bundleID)")
    }
    
    func stopProcessing(for bundleID: String) {
        processingNodes.removeValue(forKey: bundleID)
        inputNodes.removeValue(forKey: bundleID)
        print("Stopped 8D processing for: \(bundleID)")
    }
}

class EightDAudioProcessor {
    let node: AVAudioNode
    
    init() {
        // Create an audio unit for spatialization
        let audioComponentDescription = AudioComponentDescription(
            componentType: kAudioUnitType_FormatConverter,
            componentSubType: kAudioUnitSubType_AUConverter,
            componentManufacturer: kAudioUnitManufacturer_Apple,
            componentFlags: 0,
            componentFlagsMask: 0
        )
        
        // In production, implement proper 8D audio processing with:
        // - HRTF (Head-Related Transfer Function) filters
        // - Dynamic panning that rotates over time
        // - Reverb and spatial effects
        // - Phase manipulation for binaural effect
        
        node = AVAudioUnit(componentDescription: audioComponentDescription)!
    }
    
    func process(buffer: AVAudioPCMBuffer) -> AVAudioPCMBuffer {
        // Apply 8D audio effects:
        // 1. Split stereo into left/right channels
        // 2. Apply time-varying panning (circular motion)
        // 3. Add HRTF filtering for 3D spatialization
        // 4. Mix back to stereo output
        
        // Simplified placeholder implementation
        return buffer
    }
}
