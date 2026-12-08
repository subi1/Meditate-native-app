import Foundation
import SwiftData

@Model final class MeditationSession {
    var id: UUID; var date: Date; var duration: Int
    var type: SessionType; var sound: Sound; var notes: String?
    var syncedAt: Date?; var healthKitID: String?
    init(id: UUID = UUID(), date: Date = Date(), duration: Int, type: SessionType, sound: Sound, notes: String? = nil) {
        self.id = id; self.date = date; self.duration = duration; self.type = type; self.sound = sound; self.notes = notes
    }
}

enum SessionType: String, Codable, CaseIterable {
    case timer = "timer", guided = "guided", breathing = "breathing"
    var displayName: String { switch self { case .timer: "Timer"; case .guided: "Guided"; case .breathing: "Breathing" } }
}

enum Sound: String, Codable, CaseIterable {
    case none = "none", peaceful = "peaceful", rain = "rain", ocean = "ocean"
    case forest = "forest", fire = "fire", bowl = "bowl"
    case whitenoise = "whitenoise", pinknoise = "pinknoise", brownnoise = "brownnoise"
    var displayName: String { rawValue.capitalized }
    var icon: String {
        switch self {
        case .none: "speaker.slash.fill"; case .peaceful: "sparkles"
        case .rain: "cloud.rain.fill"; case .ocean: "waveform.path.ecg"
        case .forest: "leaf.fill"; case .fire: "flame.fill"
        case .bowl: "music.note"; case .whitenoise, .pinknoise, .brownnoise: "waveform"
        }
    }
}