import Foundation
import SwiftData

final class PersistenceController {
    static let shared = PersistenceController()
    let container: ModelContainer
    
    private init() {
        let schema = Schema([MeditationSession.self, UserSettings.self, GuidedSessionModel.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false, cloudKitDatabase: .private("iCloud.com.yourname.meditate"))
        do { container = try ModelContainer(for: schema, configurations: [config]) }
        catch { fatalError("Could not create ModelContainer: \(error)") }
    }
    func saveContext() { try? container.mainContext.save() }
}

@Model final class UserSettings {
    var hapticsEnabled: Bool = true; var backgroundAudio: Bool = true
    var wakeLock: Bool = true; var autoSave: Bool = true
    var dailyReminder: Bool = false; var reminderTime: Date = Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date())!
    var weeklyGoal: Int = 70; var lastSyncDate: Date?; var isPremium: Bool = false
}

@Model final class GuidedSessionModel {
    var id: UUID; var title: String; var category: String; var duration: Int
    var teacher: String; var audioURL: String?; var thumbnailURL: String?
    var isPremium: Bool; var isDownloaded: Bool = false; var localAudioPath: String?
    init(id: UUID = UUID(), title: String, category: String, duration: Int, teacher: String, audioURL: String? = nil, thumbnailURL: String? = nil, isPremium: Bool = false) {
        self.id = id; self.title = title; self.category = category; self.duration = duration
        self.teacher = teacher; self.audioURL = audioURL; self.thumbnailURL = thumbnailURL; self.isPremium = isPremium
    }
}