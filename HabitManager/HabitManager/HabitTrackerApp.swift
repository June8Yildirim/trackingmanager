//
//  HabitTrackerApp.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//

import SwiftData
import SwiftUI
import Foundation
// MARK: - App Entry Point

struct HabitTrackerApp: View {
    let modelContainer: ModelContainer
    
    var body: some View {
        HabitListView()
            .modelContainer(modelContainer)
            .onAppear {
                // Create sample data if needed
                let context = modelContainer.mainContext
                SampleDataManager.createSampleData(in: context)
            }
    }
}
