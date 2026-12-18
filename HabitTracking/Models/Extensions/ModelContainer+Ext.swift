//
//  ModelContainer.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//
import SwiftData
import SwiftUI

extension ModelContainer {
    /// The one container the app uses — shared by the UI, background tasks, notifications and Siri/Shortcuts,
    /// so the store is never opened twice with CloudKit in the same process.
    static let shared: ModelContainer = habitTrackerContainer

    static var habitTrackerContainer: ModelContainer {
        // Previews get a throwaway in-memory store; opening the real CloudKit store there
        // fails and the fatalError below would leave the canvas blank.
        if SharedStore.isRunningForPreviews {
            return try! ModelContainer(for: SharedStore.schema,
                                       configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        }
        do {
            // Store lives in the App Group so the widget can share it; syncs via CloudKit
            return try SharedStore.makeContainer(cloudKit: true)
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
