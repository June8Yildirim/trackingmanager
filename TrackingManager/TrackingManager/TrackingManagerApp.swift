//
//  TrackingManagerApp.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-23.
//

import SwiftData
import SwiftUI

@main
struct TrackingManagerApp: App {

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(Toaster())
                .environment(Theme())
                .environment(MoodTracker())
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: [
            Habit.self, ScheduleHabit.self, ReminderHabit.self,
            DailyHabitStatus.self, HabitSession.self, SkippedHabit.self,
            ScheduleHabit.self, CompletedHabit.self,HabitCategory.self, HabitGoal.self
        ])
    }
}
