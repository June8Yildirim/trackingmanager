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
        // Sample data can be added manually or through previews
        // SwiftData will persist data automatically
    }
}
