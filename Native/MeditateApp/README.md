# Meditate — Native iOS App

A complete native iOS meditation app built with SwiftUI, SwiftData, and modern iOS frameworks.

## Features

- **Timer** — Open/preset durations, ambient sounds, interval bells, prepare phase
- **Guided Sessions** — 15 sessions across 5 categories (Sleep, Anxiety, Focus, Morning, Body)
- **Breathing** — Box, 4-7-8, Coherent, Custom patterns with animated ring
- **Progress** — Streak, totals, weekly goal, calendar heatmap
- **Ambient Sounds** — 9 procedural sounds (Peaceful, Rain, Ocean, Forest, Fire, Bowl, White/Pink/Brown Noise)
- **HealthKit** — Saves mindful minutes to Apple Health
- **CloudKit** — Cross-device sync
- **StoreKit** — Premium subscription (monthly/yearly/lifetime)
- **Widgets** — Home Screen, Lock Screen, StandBy support
- **Background Audio** — Plays with screen locked
- **HealthKit** — Saves mindful minutes
- **StoreKit 2** — Premium subscriptions
- **CloudKit** — Cross-device sync
- **Widgets** — Home/Lock Screen widgets

## Requirements

- Xcode 15+
- iOS 17.0+
- Swift 5.9+
- Apple Developer Account (for capabilities)

## Setup

### 1. Create Xcode Project

```
File → New → Project → iOS → App
Product Name: Meditate
Interface: SwiftUI
Language: Swift
Storage: SwiftData
Bundle ID: com.yourname.meditate
```

### 2. Add Files to Xcode

Drag the `MeditateApp` folder into Xcode Project Navigator:
- Check "Copy items if needed"
- Target: ✓ Meditate, ✓ MeditateWidget

### 3. Configure Capabilities (Signing & Capabilities)

| Capability | Settings |
|------------|----------|
| Background Modes | ✓ Audio, Background processing, Remote notifications |
| HealthKit | On |
| iCloud | CloudKit ✓ → Container: `iCloud.com.yourname.meditate` |
| In-App Purchase | On |
| Push Notifications | On |
| App Groups | `group.com.yourname.meditate` |
| Keychain Sharing | On |

### 4. Info.plist Keys (Info tab)

| Key | Type | Value |
|-----|------|-------|
| UIBackgroundModes | Array | audio, background-processing, remote-notification |
| NSHealthShareUsageDescription | String | "Meditate saves meditation sessions to Apple Health..." |
| NSHealthUpdateUsageDescription | String | "Meditate saves meditation sessions to Apple Health..." |
| NSCameraUsageDescription | String | "Used for profile photo." |
| NSMicrophoneUsageDescription | String | "Used for breath detection." |
| ITSAppUsesNonExemptEncryption | Boolean | NO |

### 4. Add Sounds

1. Convert audio to `.caf` format:
```bash
afconvert -f caff -d LEI16@44100 input.mp3 output.caf
```

2. Required files in `Resources/Sounds/`:
- `peaceful.caf` (30s loop)
- `rain.caf` (30s loop)
- `ocean.caf` (30s loop)
- `forest.caf` (30s loop)
- `fire.caf` (30s loop)
- `bowl.caf` (5s strike)
- `bell.caf` (2s interval)
- `whitenoise.caf` (10s loop)
- `pinknoise.caf` (10s loop)
- `brownnoise.caf` (10s loop)

### 5. App Icons

Open `Assets.xcassets` → `AppIcon` → Drag 1024×1024 PNG → [appicon.co](https://appicon.co) → Download → Drag folder

### 6. Widget Extension

Already created: `MeditateWidget` target with `MeditationWidget.swift` and `WidgetBundle.swift`

### 7. Build & Run

1. Select your iPhone (or Simulator)
2. `Cmd+Shift+K` (Clean) → `Cmd+B` (Build) → `Cmd+R` (Run)

## Project Structure

```
MeditateApp/
├── App/
│   ├── MeditateApp.swift      ✓
│   ├── AppDelegate.swift      ✓
│   └── AppState.swift         ✓
├── Core/
│   ├── Audio/
│   │   ├── AudioEngine.swift  ✓
│   │   └── SoundManager.swift
│   ├── Data/
│   │   ├── SessionStore.swift ✓
│   │   ├── PersistenceController.swift ✓
│   │   └── Models/
│   │       ├── MeditationSession.swift ✓
│   │       └── GuidedSessionModel.swift ✓
│   ├── HealthKit/
│   │   └── HealthKitManager.swift ✓
│   ├── CloudKit/
│   │   └── CloudKitManager.swift ✓
│   ├── StoreKit/
│   │   └── StoreManager.swift ✓
│   └── Widgets/
│       ├── MeditationWidget.swift ✓
│       └── WidgetBundle.swift ✓
├── Features/
│   ├── Timer/TimerView.swift   ✓
│   ├── Guided/GuidedView.swift ✓
│   ├── Breathing/BreathingView.swift ✓
│   └── Progress/ProgressView.swift ✓
├── UI/
│   ├── Components/
│   │   ├── ScaleButtonStyle.swift ✓
│   │   └── Color+Hex.swift ✓
│   └── Views/ContentView.swift ✓
└── Resources/Sounds/           (add .caf files)
```

## Capabilities Checklist

- [ ] Background Modes (Audio, Background Processing, Remote Notifications)
- [ ] HealthKit
- [ ] iCloud (CloudKit + Container)
- [ ] In-App Purchase
- [ ] Push Notifications
- [ ] App Groups (`group.com.yourname.meditate`)
- [ ] Keychain Sharing

## Testing Checklist

- [ ] App launches on device
- [ ] Timer starts/pauses/resets
- [ ] Background audio works (lock screen)
- [ ] HealthKit permission → saves sessions
- [ ] In-App Purchase works (Sandbox)
- [ ] CloudKit syncs across devices
- [ ] Widgets appear on Home/Lock Screen
- [ ] Notifications fire on session complete

## Build for App Store

1. `Product → Archive`
2. `Distribute App` → `App Store Connect`
3. Fill metadata in App Store Connect
4. Submit for Review

## License

MIT — Free to use, modify, distribute.