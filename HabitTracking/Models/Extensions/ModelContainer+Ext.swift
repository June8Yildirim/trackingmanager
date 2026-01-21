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
            Team.self,
            SharedHabitParticipant.self,
            TeamInvitation.self,
            SleepRecord.self,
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
            let errorMessage = """
            Failed to create ModelContainer.
            Error: \(error)
            
            This usually happens when:
            1. The database schema has changed and there's a mismatch
            2. There's a CloudKit synchronization issue
            3. The database file is corrupted
            
            To fix this, try:
            - Deleting the app from the simulator/device and reinstalling
            - Resetting the simulator/device
            - If using CloudKit, check your iCloud account settings
            """
            print(errorMessage)
            fatalError(errorMessage)
        }
    }
}
