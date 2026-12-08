import Foundation
import SwiftData

@MainActor final class SessionStore {
    static let shared = SessionStore()
    private let context: ModelContext
    private init() { self.context = PersistenceController.shared.container.mainContext }
    
    func saveSession(_ session: MeditationSession) { context.insert(session); try? context.save() }
    func fetchAllSessions() -> [MeditationSession] {
        let descriptor = FetchDescriptor<MeditationSession>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }
    func fetchSessions(from startDate: Date) -> [MeditationSession] {
        let predicate = #Predicate<MeditationSession> { $0.date >= startDate }
        let descriptor = FetchDescriptor<MeditationSession>(predicate: predicate, sortBy: [SortDescriptor(\.date, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }
    func getUnsyncedSessions() -> [MeditationSession] {
        let predicate = #Predicate<MeditationSession> { $0.syncedAt == nil }
        let descriptor = FetchDescriptor<MeditationSession>(predicate: predicate)
        return (try? context.fetch(descriptor)) ?? []
    }
    func markAsSynced(_ session: MeditationSession) { session.syncedAt = Date(); try? context.save() }
    func deleteSession(_ session: MeditationSession) { context.delete(session); try? context.save() }
    func mergeRemoteRecords(_ records: [CKRecord]) { /* Merge logic */ }
}