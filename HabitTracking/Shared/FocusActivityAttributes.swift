//
//  FocusActivityAttributes.swift
//  HabitTracking
//
//  Shared by the app (starts/ends the Live Activity) and the widget extension (draws it).
//

import ActivityKit
import Foundation

nonisolated struct FocusActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        /// When the countdown reaches zero. While paused, when it would end if resumed now.
        var endDate: Date
        /// True once the session has finished.
        var isComplete: Bool = false
        /// Seconds left while paused; nil while the countdown runs.
        var pausedRemaining: Int? = nil
        /// Pomodoro round, shown as "2/4"; nil for a plain timer or a break.
        var round: Int? = nil
        var rounds: Int? = nil

        var isPaused: Bool { pausedRemaining != nil }
    }

    /// The habit being focused on, "Focus" when none is picked, or the kind of break.
    var title: String
    var icon: String
    var colorHex: String
    /// Length of this phase, for the progress bar.
    var totalSeconds: Int
}
