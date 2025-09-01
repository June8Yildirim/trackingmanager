//
//  MoodScreen.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-31.
//

import SwiftData
import SwiftUI

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: EmojiItem.self,
        Mood.self,
        Habit.self,
        configurations: config
    )
    MoodScreen()
        .modelContainer(container)
        .environment(MoodTracker(modelContext: container.mainContext))
}
struct MoodScreen: View {
    @Environment(MoodTracker.self) private var moodTracker
    @Environment(\.colorScheme) private var colorScheme
    @State private var isAddMoodVisible: Bool = false
    @State private var selectedDate: Date = Date()

    var body: some View {
        NavigationView {

            ZStack {
                Color.backgroundPrimary(for: colorScheme).ignoresSafeArea()
                ScrollView {
                    VStack {
                        Text("How are you feeling today?")
                            .font(.title2)
                            .padding()
                        MonthlyMoodCalendarView(selectedDate: $selectedDate)

                    }
                }
                .navigationTitle("Daily Mood")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: {
                            isAddMoodVisible.toggle()
                        }) {
                            Image(systemName: "plus.square")
                        }
                    }
                }
            }
        }
    }

}

enum MoodCategory: String {
    case positive = "Positive"
    case neutral = "Neutral"
    case negative = "Negative"
}

