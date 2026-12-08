import SwiftUI
import SwiftData
import AVFoundation
import UserNotifications

@main
struct MeditateApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var appState = AppState()
    @StateObject private var audioEngine = AudioEngine.shared
    @StateObject private var storeManager = StoreManager.shared
    @StateObject private var healthKit = HealthKitManager.shared
    @StateObject private var cloudKit = CloudKitManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(audioEngine)
                .environmentObject(storeManager)
                .environmentObject(healthKit)
                .environmentObject(cloudKit)
                .preferredColorScheme(.dark)
                .onAppear { setupApp() }
        }
        .modelContainer(PersistenceController.shared.container)
    }
    
    private func setupApp() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
        audioEngine.configureBackgroundAudio()
        healthKit.requestAuthorization()
        Task { await StoreManager.shared.loadProducts() }
        cloudKit.setupSync()
    }
}