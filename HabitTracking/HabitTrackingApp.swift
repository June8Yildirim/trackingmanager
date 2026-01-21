//
//  HabitTrackingApp.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI
import SwiftData
import BackgroundTasks


@main
struct HabitTrackingApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var backgroundService = BackgroundFetchService()
    let container: ModelContainer
    
    private let backgroundTaskIdentifier = "ca.yildirim.HabitTracking.refresh"
    
    init() {
        container = ModelContainer.habitTrackerContainer
        setupBackgroundFetch()
       
    }
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .onAppear {
                    backgroundService.setup(modelContainer: container)
//                    #if DEBUG || targetEnvironment(simulator) || DEVELOPMENT
                        let context = ModelContext(container)
                        DataSeeder.shared.loadSampleDataIfNeeded(context: context)
//                    #endif
                }
                .onChange(of: scenePhase) { oldPhase, newPhase in
                    if newPhase == .background {
                        scheduleBackgroundFetch()
                    }
                }
        }
        .modelContainer(container)
    }
    
    private func setupBackgroundFetch() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: backgroundTaskIdentifier,
            using: nil
        ) { task in
            self.handleBackgroundFetch(task: task as! BGAppRefreshTask)
        }
        print("✅ Background fetch handler registered")
    }
    
    private func scheduleBackgroundFetch() {
        let request = BGAppRefreshTaskRequest(identifier: backgroundTaskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60) // 15 minutes minimum
        
        do {
            try BGTaskScheduler.shared.submit(request)
            print("✅ Background fetch scheduled")
        } catch {
            print("❌ Could not schedule background fetch: \(error)")
        }
    }
    
    private func handleBackgroundFetch(task: BGAppRefreshTask) {
        scheduleBackgroundFetch() // Schedule next fetch
        
        task.expirationHandler = {
            print("⏰ Background task expired")
            task.setTaskCompleted(success: false)
        }
        
        // Perform your background work
        Task { @MainActor in
            await backgroundService.performBackgroundFetch()
            task.setTaskCompleted(success: true)
        }
    }
}
