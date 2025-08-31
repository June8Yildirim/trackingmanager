//
//  ContentView.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-23.
//

import CoreData
import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.modelContext) private var context

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color.backgroundPrimary(for: colorScheme).ignoresSafeArea()
                TapBarView()
            }
        }
    }

}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    
    do {
        let container = try ModelContainer(
            for: Habit.self,
            CompletedHabit.self,
            ReminderHabit.self,
            ScheduleHabit.self,
            HabitSession.self,
            SkippedHabit.self,
            configurations: config
        )
        
        return ContentView()
            .environment(Toaster())
            .environment(MoodTracker())
            .environment(Theme())
            .modelContainer(container)
            .preferredColorScheme(.dark)
    } catch {
        // Fallback preview if container creation fails
        return ContentView()
            .environment(Toaster())
            .environment(MoodTracker())
            .environment(Theme())
            .preferredColorScheme(.dark)
    }
}
