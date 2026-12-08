import Foundation; import CloudKit; import Combine
final class CloudKitManager: ObservableObject {
    static let shared = CloudKitManager()
    let container = CKContainer(identifier: "iCloud.com.yourname.meditate")
    let privateDB: CKDatabase; let sharedDB: CKDatabase
    @Published var isSyncing = false; @Published var lastSyncDate: Date?; @Published var syncError: Error?
    private var cancellables = Set<AnyCancellable>()
    private init() { privateDB = container.privateCloudDatabase; sharedDB = container.sharedCloudDatabase; setupSubscriptions() }
    
    func setupSync() {
        container.accountStatus { [weak self] status, error in
            DispatchQueue.main.async {
                switch status {
                case .available: self?.performFullSync()
                case .noAccount: print("No iCloud account")
                case .restricted, .couldNotDetermine: print("iCloud restricted")
                @unknown default: break
                }
            }
        }
    }
    
    func performFullSync() {
        isSyncing = true; uploadLocalSessions(); downloadRemoteChanges()
        DispatchQueue.main.async { self.lastSyncDate = Date(); self.isSyncing = false }
    }
    
    private func uploadLocalSessions() {
        let sessions = SessionStore.shared.getUnsyncedSessions()
        let records = sessions.map { session -> CKRecord in
            let record = CKRecord(recordType: "MeditationSession")
            record["id"] = session.id.uuidString; record["date"] = session.date as CKRecordValue
            record["duration"] = session.duration as CKRecordValue; record["type"] = session.type.rawValue as CKRecordValue
            record["sound"] = session.sound.rawValue as CKRecordValue; record["notes"] = session.notes as CKRecordValue?
            record["syncedAt"] = Date() as CKRecordValue; return record
        }
        let operation = CKModifyRecordsOperation(recordsToSave: records, recordIDsToDelete: nil)
        operation.savePolicy = .changedKeys
        operation.modifyRecordsResultBlock = { result in switch result { case .success: print("Uploaded \(records.count) sessions"); case .failure(let error): print("Upload failed: \(error)") } }
        privateDB.add(operation)
    }
    
    private func downloadRemoteChanges() {
        let query = CKQuery(recordType: "MeditationSession", predicate: NSPredicate(value: true))
        query.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        let operation = CKQueryOperation(query: query); operation.desiredKeys = ["id", "date", "duration", "type", "sound", "notes"]
        var newRecords: [CKRecord] = []
        operation.recordMatchedBlock = { recordID, result in switch result { case .success(let record): newRecords.append(record); case .failure(let error): print("Record fetch error: \(error)") } }
        operation.queryResultBlock = { [weak self] result in switch result { case .success: self?.processRemoteRecords(newRecords); case .failure(let error): print("Download failed: \(error)") } }
        privateDB.add(operation)
    }
    
    private func processRemoteRecords(_ records: [CKRecord]) { SessionStore.shared.mergeRemoteRecords(records) }
    
    private func setupSubscriptions() {
        let subscription = CKQuerySubscription(recordType: "MeditationSession", predicate: NSPredicate(value: true), subscriptionID: "meditation-changes", options: [.firesOnRecordCreation, .firesOnRecordUpdate, .firesOnRecordDeletion])
        let notificationInfo = CKSubscription.NotificationInfo(); notificationInfo.shouldSendContentAvailable = true; subscription.notificationInfo = notificationInfo
        privateDB.save(subscription) { _, error in if let error = error, (error as NSError).code != CKError.serverRecordChanged.rawValue { print("Subscription error: \(error)") } }
    }
}