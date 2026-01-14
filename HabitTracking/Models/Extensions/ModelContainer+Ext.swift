//
//  ModelContainer.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//
import SwiftData
import SwiftUI

extension ModelContainer {
    static var habitTrackerContainer: ModelContainer {
        let schema = Schema([
            Habit.self,
            HabitCompletion.self,
            HabitActivation.self,
//            HabitSkipping.self,
//            HabitReminder.self,
//            HabitMilestone.self,
            HabitTag.self,
            Mood.self,
            EmojiItem.self,
            HabitTemplate.self,
            UserProfile.self,
        ])

        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .automatic
        )

        do {
            return try ModelContainer(
                for: schema,
                configurations: [configuration]
            )
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
}
