import Foundation; import HealthKit; import Combine
final class HealthKitManager: ObservableObject {
    static let shared = HealthKitManager()
    let healthStore = HKHealthStore()
    @Published var isAuthorized = false; @Published var weeklyMindfulMinutes = 0
    private let mindfulType = HKObjectType.categoryType(forIdentifier: .mindfulSession)!
    private init() {}
    
    func requestAuthorization() {
        let typesToRead: Set = [HKObjectType.categoryType(forIdentifier: .mindfulSession)!]
        let typesToWrite: Set = [HKObjectType.categoryType(forIdentifier: .mindfulSession)!]
        healthStore.requestAuthorization(toShare: typesToWrite, read: typesToRead) { [weak self] success, error in
            DispatchQueue.main.async { self?.isAuthorized = success; if success { self?.fetchRecentSessions(); self?.setupObserver() } }
        }
    }
    
    func saveMeditationSession(_ session: MeditationSession) {
        guard isAuthorized else { return }
        let startDate = session.date; let endDate = startDate.addingTimeInterval(TimeInterval(session.duration))
        let mindfulSample = HKCategorySample(type: HKObjectType.categoryType(forIdentifier: .mindfulSession)!, value: HKCategoryValueNotApplicable.rawValue, start: startDate, end: endDate, metadata: [
            HKMetadataKeyMetadataVersion: "1.0", "app_name": "Meditate", "session_type": session.type.rawValue, "session_id": session.id.uuidString ])
        healthStore.save(mindfulSample) { success, error in if let error = error { print("Failed to save mindful session: \(error)") } else { print("Saved mindful session to HealthKit") } }
    }
    
    func fetchRecentSessions() {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        let predicate = HKQuery.predicateForSamples(withStart: weekAgo, end: Date(), options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        let query = HKSampleQuery(sampleType: HKObjectType.categoryType(forIdentifier: .mindfulSession)!, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: [sortDescriptor]) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample] else { return }
            DispatchQueue.main.async { self?.calculateWeeklyTotal(samples) }
        }
        healthStore.execute(query)
    }
    
    private func calculateWeeklyTotal(_ samples: [HKCategorySample]) {
        let totalSeconds = samples.reduce(0) { $0 + $1.endDate.timeIntervalSince($1.startDate) }
        DispatchQueue.main.async { self.weeklyMindfulMinutes = Int(totalSeconds / 60) }
    }
    
    private func setupObserver() {
        let observerQuery = HKObserverQuery(sampleType: HKObjectType.categoryType(forIdentifier: .mindfulSession)!, predicate: nil) { [weak self] _, completion, error in
            if let error = error { print("HealthKit observer error: \(error)") } else { self?.fetchRecentSessions() }
            completion()
        }
        healthStore.execute(observerQuery)
        healthStore.enableBackgroundDelivery(for: HKObjectType.categoryType(forIdentifier: .mindfulSession)!, frequency: .immediate) { _, _ in }
    }
}