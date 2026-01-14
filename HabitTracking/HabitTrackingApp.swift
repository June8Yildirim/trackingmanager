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
    }
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .onAppear {
                    #if DEBUG || targetEnvironment(simulator) || DEVELOPMENT
                        let context = ModelContext(container)
                        DataSeeder.shared.loadSampleDataIfNeeded(context: context)
                    #endif
                }
        }
        .modelContainer(container)
    }
}
