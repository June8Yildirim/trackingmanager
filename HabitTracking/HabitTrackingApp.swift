//
//  HabitTrackingApp.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI
import SwiftData

@main
struct HabitTrackingApp: App {
    let container: ModelContainer
    
    init() {
        container = ModelContainer.habitTrackerContainer
        
        // Load sample data in simulator/preview if database is empty
        #if DEBUG
        loadSampleDataIfNeeded()
        #endif
    }
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(container)
    }
    
    private func loadSampleDataIfNeeded() {
        let context = container.mainContext
        let descriptor = FetchDescriptor<Habit>()
        
        do {
            let habits = try context.fetch(descriptor)
            // Only load sample data if database is empty
            if habits.isEmpty {
                SampleDataGenerator.generateSampleData(in: context)
                print("✅ Sample data loaded successfully")
            }
        } catch {
            print("Failed to check for existing data: \(error)")
        }
    }
}
