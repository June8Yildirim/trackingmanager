//
//  HabitManagerApp.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//

import SwiftUI
import SwiftData

@main
struct HabitManagerApp: App {
    let modelContainer = ModelContainer.habitTrackerContainer
 

    var body: some Scene {
        WindowGroup {
            HabitTrackerApp(modelContainer: modelContainer)
                .modelContainer(modelContainer)
                .preferredColorScheme(.dark)
                .environment(TimerViewModel())
                .environment(MoodTracker(modelContext: modelContainer.mainContext))
        }
      
    }
}
