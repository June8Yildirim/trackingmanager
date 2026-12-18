//
//  AppRouter.swift
//  HabitTracking
//
//  App-wide navigation driven from outside the view tree (notification taps, widget links).
//

import SwiftUI

@MainActor
@Observable
final class AppRouter {
    static let shared = AppRouter()

    enum Tab {
        static let home = 0
        static let habits = 1
        static let mood = 2
        static let reports = 3
        static let focus = 4
    }

    var selectedTab: Int = Tab.home

    /// Set when the Mood screen should open today's mood entry sheet.
    var isMoodEntryRequested = false

    /// The habit that was just created, so Home can scroll to it and its row can
    /// play its "inked in" entrance once. The row clears it after playing.
    var justAddedHabitID: UUID?

    private init() {
        #if DEBUG
        // Debug builds: launch straight into a tab, e.g. `-startTab 3` for Reports.
        if UserDefaults.standard.object(forKey: "startTab") != nil {
            let tab = UserDefaults.standard.integer(forKey: "startTab")
            selectedTab = tab
        }
        #endif
    }

    func openMoodEntry() {
        selectedTab = Tab.mood
        isMoodEntryRequested = true
    }

    func openFocusTimer() {
        selectedTab = Tab.focus
    }

    /// Handles habittracking:// links from widgets.
    func handle(url: URL) {
        guard url.scheme == "habittracking" else { return }
        switch url.host() {
        case "mood": openMoodEntry()
        case "today": selectedTab = Tab.home
        case "focus": openFocusTimer()
        default: break
        }
    }
}
