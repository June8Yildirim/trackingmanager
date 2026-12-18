//
//  BackgroundService.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-14.
//

import SwiftUI
import SwiftData
import BackgroundTasks
import UserNotifications

/// Plain shared service: the BGTask handler runs outside any view, so this must not be a @StateObject.
final class BackgroundFetchService {
    static let shared = BackgroundFetchService()

    private var modelContainer: ModelContainer?

    private init() {}
    
    @MainActor
    func setup(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }
    
    @MainActor
    func performBackgroundFetch() async {
        print("🔄 Starting background fetch...")
        
        guard let container = modelContainer else {
            print("❌ No model container available")
            return
        }
        
        let context = ModelContext(container)
        
        // Update streak calculations for all habits.
        // SwiftData syncs to CloudKit automatically once the context is saved.
        await updateStreaks(context: context)
        
        print("✅ Background fetch completed")
    }
    
    @MainActor
    private func updateStreaks(context: ModelContext) async {
        do {
            let activeStatus = HabitStatus.active
            let descriptor = FetchDescriptor<Habit>(
                predicate: #Predicate<Habit> { habit in
                    habit.status == activeStatus
                }
            )
            let habits = try context.fetch(descriptor)
            
            // Recalculate every streak: resets broken ones, keeps ones protected by a streak freeze.
            // updateStreak() only writes when the value changes, so unchanged habits cause no sync traffic.
            var changedCount = 0
            for habit in habits where !Task.isCancelled {
                let before = habit.currentStreak
                habit.updateStreak()
                if habit.currentStreak != before { changedCount += 1 }
            }
            
            if context.hasChanges {
                try context.save()
            }
            print("✅ Updated streaks for \(changedCount) of \(habits.count) habits")
        } catch {
            print("❌ Error updating streaks: \(error)")
        }
    }
    
}
