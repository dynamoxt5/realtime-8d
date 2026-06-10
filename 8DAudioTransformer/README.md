# 8D Audio Transformer for macOS

A real-time 8D audio transformer application for macOS that allows you to select which app's audio to convert to 8D spatial audio from the menu bar.

## Features

- 🎧 **Real-time 8D Audio Processing**: Transform any app's audio into immersive 8D spatial audio
- 📱 **Menu Bar Interface**: Easy access from your macOS menu bar
- 🎯 **App Selection**: Choose which running apps should have their audio converted
- ⚡ **Low Latency**: Optimized for minimal audio delay
- 🔄 **Dynamic Spatialization**: Continuously rotating sound field for true 8D experience

## Requirements

- macOS 12.0 (Monterey) or later
- Xcode 14.0 or later (for building)
- Screen Recording permission (for audio capture)

## Architecture

The application consists of several key components:

### 1. AppDelegate (main.swift)
- Manages the menu bar interface
- Monitors running applications for audio playback
- Handles user selection of apps for 8D processing

### 2. AudioEngine
- Core audio processing pipeline
- Manages AVAudioEngine and audio nodes
- Routes selected app audio through 8D processors

### 3. EightDAudioProcessor
- Implements 8D audio effects including:
  - HRTF (Head-Related Transfer Function) filtering
  - Dynamic panning with circular rotation
  - Delay effects (Haas effect for depth)
  - Reverb for spatial ambiance
  - Phase manipulation for binaural effect

### 4. AudioCaptureManager
- Captures audio from specific applications
- Uses CoreAudio APIs for device management
- Detects which apps are currently playing audio

## Building the Application

### Step 1: Open in Xcode

```bash
cd /workspace/8DAudioTransformer
open 8DAudioTransformer.xcodeproj
```

### Step 2: Create Xcode Project

Since we're providing source files, you'll need to create an Xcode project:

1. Open Xcode
2. Create new project → macOS → App
3. Name: "8DAudioTransformer"
4. Interface: Storyboard (or SwiftUI)
5. Language: Swift
6. Add all provided .swift files to the project

### Step 3: Configure Entitlements

Create an entitlements file with these capabilities:
- Audio Input
- Screen Recording (for audio capture)

### Step 4: Build and Run

1. Select your development team in Signing & Capabilities
2. Set deployment target to macOS 12.0+
3. Build (⌘B) and Run (⌘R)

## Installation

After building:

1. The app will appear in your menu bar as "🎧 8D"
2. Click the icon to see the list of apps playing audio
3. Select apps you want to apply 8D audio to
4. Enjoy immersive spatial audio!

## How It Works

### 8D Audio Processing Pipeline

1. **Audio Capture**: The app captures system audio from selected applications
2. **HRTF Filtering**: Applies head-related transfer functions to simulate 3D sound
3. **Dynamic Panning**: Continuously rotates the audio image around the listener
4. **Delay Effects**: Adds micro-delays for depth perception (Haas effect)
5. **Reverb**: Applies spatial reverb for room ambiance
6. **Output**: Processes audio is routed back to your output device

### Mathematical Foundation

The 8D effect uses:
- **Sinusoidal panning**: `pan = sin(rotationAngle + time * speed)`
- **HRTF gains**: `leftGain = cos((pan + 1) * π/4)`, `rightGain = sin((pan + 1) * π/4)`
- **Delay times**: 0.5-1ms interaural time difference
- **Rotation speed**: ~0.5 radians/second (completes full circle every ~12 seconds)

## Important Notes

### Permissions Required

On modern macOS (Monterey and later), the app requires:

1. **Screen Recording Permission**: 
   - System Preferences → Security & Privacy → Privacy → Screen Recording
   - This is needed for audio capture from other apps

2. **Accessibility** (optional):
   - For better app detection and control

### Limitations

- Some DRM-protected content may not be capturable
- Audio latency depends on system configuration
- May require additional setup for multi-output devices

## Troubleshooting

### No Apps Detected
- Ensure apps are actually playing audio
- Check Screen Recording permissions
- Restart the application

### Audio Quality Issues
- Reduce number of simultaneously processed apps
- Check audio sample rate settings (44.1kHz or 48kHz recommended)

### App Crashes
- Check Console.app for error logs
- Ensure all required frameworks are linked

## Development

### Project Structure

```
8DAudioTransformer/
├── main.swift                 # App entry point and menu bar controller
├── AudioEngine.swift          # Core audio processing
├── EightDAudioProcessor.swift # 8D audio effects implementation
├── AudioCaptureManager.swift  # Audio capture and app detection
├── Info.plist                # App configuration
└── README.md                 # This file
```

### Customizing 8D Effect

You can modify the 8D effect parameters in `EightDAudioProcessor.swift`:

```swift
private let rotationSpeed: Float = 0.5  // Adjust rotation speed
let delaySamples = Int(20 + panPosition * 10)  // Adjust delay range
let reverbAmount: Float = 0.2  // Adjust reverb intensity
```

## Legal Considerations

- Respect copyright and DRM restrictions
- Only process audio you have rights to modify
- This tool is for personal use

## License

This project is provided as-is for educational purposes.

## Support

For issues and feature requests, please check:
- macOS Console logs for debugging information
- Apple Developer Documentation for CoreAudio APIs
- Audio engineering resources for 8D/HRTF implementation details

---

**Enjoy your immersive 8D audio experience!** 🎧✨
