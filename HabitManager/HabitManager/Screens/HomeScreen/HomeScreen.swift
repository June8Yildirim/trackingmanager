//
//  HomeScreen.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-31.
//

import Foundation
import SwiftData
import SwiftUI

struct HomeScreen: View {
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


#Preview {
    do {
        // Create a temporary in-memory container for preview
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: Habit.self,
            HabitCompletion.self,
            HabitActivation.self,
            HabitSkipping.self,
            HabitReminder.self,
            HabitMilestone.self,
            HabitTag.self,
            Mood.self,
            EmojiItem.self,
            HabitTemplate.self,
            UserProfile.self,
            configurations: config
        )

        return HomeScreen(modelContainer: container)
            .preferredColorScheme(.dark)
            .environment(TimerViewModel())
    } catch {
        fatalError("Failed to create model container for preview: \(error)")
    }
}
