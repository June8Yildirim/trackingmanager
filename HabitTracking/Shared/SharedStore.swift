//
//  SharedStore.swift
//  HabitTracking
//
//  Shared between the app and the widget extension.
//  The SwiftData store lives in the App Group container so the widget can read and update it.
//

import Foundation
import SwiftData

enum AppGroup {
    static let identifier = "group.ca.yildirim.HabitTracking"

    static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: identifier)
    }

    /// UserDefaults visible to both the app and the widget.
    static var defaults: UserDefaults {
        UserDefaults(suiteName: identifier) ?? .standard
    }
}

enum SharedStore {
    static let schema = Schema([
        Habit.self,
        HabitCompletion.self,
        HabitActivation.self,
        HabitTag.self,
        Mood.self,
        EmojiItem.self,
        HabitTemplate.self
    ])

    /// Location of the store inside the App Group, or nil if the App Group isn't available.
    static var storeURL: URL? {
        AppGroup.containerURL?
            .appending(path: "Library/Application Support", directoryHint: .isDirectory)
            .appending(path: "default.store")
    }

    /// Where SwiftData kept the store before it moved into the App Group (app versions ≤ 1.x).
    private static var legacyStoreURL: URL {
        URL.applicationSupportDirectory.appending(path: "default.store")
    }

    /// - Parameter cloudKit: true in the app (syncs with iCloud); false in the widget,
    ///   which only reads/writes the local store. The app syncs those changes next time it runs.
    /// True inside Xcode's preview canvas, where the App Group store and CloudKit aren't available.
    static var isRunningForPreviews: Bool {
        ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    }

    static func makeContainer(cloudKit: Bool) throws -> ModelContainer {
        let database: ModelConfiguration.CloudKitDatabase = cloudKit ? .automatic : .none

        guard let url = storeURL else {
            // App Group missing (e.g. entitlement not set up): fall back to the app's own container
            let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false, cloudKitDatabase: database)
            return try ModelContainer(for: schema, configurations: [configuration])
        }

        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        // If an existing store can't be moved, keep using it where it is rather than starting empty
        let storeLocation = (cloudKit && !migrateLegacyStoreIfNeeded(to: url)) ? legacyStoreURL : url

        let configuration = ModelConfiguration(schema: schema, url: storeLocation, cloudKitDatabase: database)
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    /// One-time copy of an existing user's data from the app's private container into the App Group.
    /// The old files are left in place as a backup.
    /// - Returns: false only if there was a store to migrate and copying it failed.
    @discardableResult
    private static func migrateLegacyStoreIfNeeded(to newURL: URL) -> Bool {
        let fm = FileManager.default
        guard !fm.fileExists(atPath: newURL.path(percentEncoded: false)),
              fm.fileExists(atPath: legacyStoreURL.path(percentEncoded: false)) else { return true }

        for suffix in ["", "-shm", "-wal"] {
            let source = URL(filePath: legacyStoreURL.path(percentEncoded: false) + suffix)
            let destination = URL(filePath: newURL.path(percentEncoded: false) + suffix)
            guard fm.fileExists(atPath: source.path(percentEncoded: false)) else { continue }
            do {
                try fm.copyItem(at: source, to: destination)
            } catch {
                print("❌ Store migration failed for \(source.lastPathComponent): \(error)")
                // Remove any partial copy so the next launch retries cleanly
                for cleanup in ["", "-shm", "-wal"] {
                    try? fm.removeItem(at: URL(filePath: newURL.path(percentEncoded: false) + cleanup))
                }
                return false
            }
        }
        print("✅ Migrated habit store into the App Group")
        return true
    }
}
