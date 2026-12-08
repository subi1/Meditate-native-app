import SwiftUI
import Combine

@MainActor
class AppState: ObservableObject {
    // Navigation
    @Published var selectedTab = 0
    @Published var showingSettings = false
    @Published var showingPaywall = false
    
    // Timer
    @Published var timerRunning = false
    @Published var timerPaused = false
    @Published var timerSeconds = 0
    @Published var timerTotal = 0
    @Published var timerMode: TimerMode = .open
    @Published var selectedSound = Sound.none
    @Published var soundVolume: Double = 0.5
    @Published var intervalBell = 300
    @Published var prepareTime = 10
    
    // Guided
    @Published var guidedFilter = "All"
    @Published var currentSession: GuidedSession?
    @Published var guidedPlaying = false
    @Published var guidedProgress: Double = 0
    
    // Breathing
    @Published var breathingRunning = false
    @Published var breathingPhase = BreathingPhase.inhale
    @Published var breathingProgress: Double = 0
    @Published var currentCycle = 0
    @Published var breathCount = 4
    @Published var selectedPattern = BreathingPattern.box
    
    // Stats
    @Published var sessions: [MeditationSession] = []
    @Published var streak = 0
    @Published var totalMinutes = 0
    @Published var totalSessions = 0
    @Published var weeklyGoal = 70
    
    // Settings
    @Published var hapticsEnabled = true
    @Published var backgroundAudio = true
    @Published var wakeLock = true
    @Published var autoSave = true
    @Published var dailyReminder = false
    @Published var reminderTime = Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date())!
    
    // Subscription
    @Published var isPremium = false
    @Published var subscriptionStatus: SubscriptionStatus = .unknown
    
    // Computed
    var weeklyProgress: Double {
        let calendar = Calendar.current
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        let weekSessions = sessions.filter { $0.date >= weekAgo }
        let weekMinutes = weekSessions.reduce(0) { $0 + $1.duration / 60 }
        return min(Double(weekMinutes) / Double(weeklyGoal), 1.0)
    }
    
    var todayMinutes: Int {
        let today = Calendar.current.startOfDay(for: Date())
        return sessions.filter { Calendar.current.isDate($0.date, inSameDayAs: today) }
            .reduce(0) { $0 + $1.duration / 60 }
    }
}

enum TimerMode { case open, countdown }

enum Sound: String, CaseIterable, Identifiable {
    case none = "none", peaceful = "peaceful", rain = "rain", ocean = "ocean", forest = "forest", fire = "fire", bowl = "bowl", whitenoise = "whitenoise", pinknoise = "pinknoise", brownnoise = "brownnoise"
    var id: String { rawValue }
    var displayName: String { rawValue.capitalized }
    var icon: String {
        switch self {
        case .none: return "speaker.slash.fill"
        case .peaceful: return "sparkles"; case .rain: return "cloud.rain.fill"
        case .ocean: return "waveform.path.ecg"; case .forest: return "leaf.fill"
        case .fire: return "flame.fill"; case .bowl: return "music.note"
        case .whitenoise, .pinknoise, .brownnoise: return "waveform"
        }
    }
    var color: Color {
        switch self {
        case .none: return .white.opacity(0.3)
        case .peaceful: return Color(hex: "ce93d8")
        case .rain: return Color(hex: "64b5f6")
        case .ocean: return Color(hex: "42a5f5")
        case .forest: return Color(hex: "81c784")
        case .fire: return Color(hex: "ffb74d")
        case .bowl: return Color(hex: "ce93d8")
        case .whitenoise, .pinknoise, .brownnoise: return .white.opacity(0.5)
        }
    }
}

enum BreathingPhase: String, CaseIterable { case inhale = "Inhale", hold = "Hold", exhale = "Exhale", holdOut = "Hold" }

enum SubscriptionStatus { case unknown, active, expired, gracePeriod, billingRetry }

struct BreathingPattern: Identifiable {
    let id = UUID()
    let name: String; let inhale: Double; let hold: Double; let exhale: Double; let holdOut: Double; let color: Color
    static let box = BreathingPattern(name: "Box", inhale: 4, hold: 4, exhale: 4, holdOut: 4, color: Color(hex: "64b5f6"))
    static let fourSevenEight = BreathingPattern(name: "4-7-8", inhale: 4, hold: 7, exhale: 8, holdOut: 0, color: Color(hex: "81c784"))
    static let coherent = BreathingPattern(name: "Coherent", inhale: 5.5, hold: 0, exhale: 5.5, holdOut: 0, color: Color(hex: "ce93d8"))
    static let custom = BreathingPattern(name: "Custom", inhale: 4, hold: 0, exhale: 6, holdOut: 0, color: Color(hex: "ffb74d"))
    static let all = [box, fourSevenEight, coherent, custom]
}

struct GuidedSession: Identifiable {
    let id = UUID()
    let title: String; let category: String; let duration: Int
    let teacher: String; let color: Color; let icon: String; let desc: String
}