//
//  FocusFilter.swift
//  HabitTracking
//
//  A Focus filter (Settings → Focus → a Focus → Add Filter → Habitizer): when that Focus
//  turns on, a focus session can start by itself. iOS doesn't let apps turn a Focus on,
//  so this is the way to tie the two together.
//

import AppIntents

struct HabitizerFocusFilter: SetFocusFilterIntent {
    static let title: LocalizedStringResource = "Focus Timer"
    static let description = IntentDescription("Start a Habitizer focus session when this Focus turns on.")

    @Parameter(title: "Start a focus session", default: false)
    var startSession: Bool

    @Parameter(title: "Minutes", default: 25)
    var minutes: Int

    @Parameter(title: "Count minutes toward")
    var habit: HabitEntity?

    var displayRepresentation: DisplayRepresentation {
        guard startSession else { return DisplayRepresentation(title: "Don't start a session") }
        let subtitle: LocalizedStringResource = habit.map { "On \($0.name)" } ?? "Just a timer"
        return DisplayRepresentation(title: "Start \(minutes)-minute focus", subtitle: subtitle)
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        // Off by default, so a Focus turning off (when iOS passes the defaults) never starts one
        let session = FocusSession.shared
        if startSession, !session.isMidSession {
            session.startFromShortcut(minutes: minutes, habitID: habit?.id)
        }
        return .result()
    }
}
