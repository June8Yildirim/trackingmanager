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
        #if DEBUG
        // Ad recordings: clean sample habits in a throwaway store (see AdDemo)
        if AdDemo.isActive { return AdDemo.makeContainer() }
        #endif
        // Store lives in the App Group so the widget can share it; syncs via CloudKit.
        do {
            return try SharedStore.makeContainer(cloudKit: true)
        } catch {
            print("⚠️ Store with iCloud failed: \(error)")
        }
        // Never crash at launch (audit H-05). Same store without iCloud: the data is all there,
        // only syncing pauses until the next launch.
        do {
            let container = try SharedStore.makeContainer(cloudKit: false)
            StoreHealth.issue = .syncUnavailable
            return container
        } catch {
            print("⚠️ Local store failed: \(error)")
        }
        // Last resort: an empty in-memory store so the app opens and explains what happened.
        // The files on disk are left untouched for the next launch or an app update to recover.
        StoreHealth.issue = .storeUnavailable
        return try! ModelContainer(for: SharedStore.schema,
                                   configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }
}


/// What went wrong opening the store at launch, if anything. Read once by the app to show a notice.
enum StoreHealth {
    enum Issue {
        /// Opened without iCloud: everything works, syncing resumes on a later launch.
        case syncUnavailable
        /// The store couldn't be opened at all; this session uses a temporary empty store.
        case storeUnavailable

        var title: String {
            switch self {
            case .syncUnavailable: "iCloud sync is paused"
            case .storeUnavailable: "Your habits couldn't be opened"
            }
        }

        var message: String {
            switch self {
            case .syncUnavailable:
                "Habitizer couldn't reach iCloud, so your habits are saved on this iPhone for now. Syncing resumes the next time the app starts with iCloud available."
            case .storeUnavailable:
                "Your saved data couldn't be loaded, so this session starts empty and nothing is deleted. Close and reopen the app, or update it from the App Store. If it keeps happening, contact support before deleting the app."
            }
        }
    }

    nonisolated(unsafe) static var issue: Issue?
}
