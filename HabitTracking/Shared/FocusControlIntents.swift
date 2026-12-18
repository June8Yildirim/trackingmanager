//
//  FocusControlIntents.swift
//  HabitTracking
//
//  Buttons for the focus timer outside the app: Pause / Resume / End on the Lock Screen and
//  Dynamic Island, and Start in Control Center. Compiled into the app and the widget extension;
//  the system always runs them in the app, which handles them through `FocusControlBridge`.
//

import AppIntents
import Foundation

nonisolated enum FocusControlAction: Sendable {
    case pause, resume, end, start
}

/// The app sets `handler` at launch. It stays nil in the widget extension, where these never run.
@MainActor
enum FocusControlBridge {
    static var handler: ((FocusControlAction) -> Void)?
}

struct PauseFocusIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Pause Focus Session"
    static let description = IntentDescription("Pauses the running focus timer.")

    init() {}

    @MainActor
    func perform() async throws -> some IntentResult {
        FocusControlBridge.handler?(.pause)
        return .result()
    }
}

struct ResumeFocusIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Resume Focus Session"
    static let description = IntentDescription("Resumes a paused focus timer.")

    init() {}

    @MainActor
    func perform() async throws -> some IntentResult {
        FocusControlBridge.handler?(.resume)
        return .result()
    }
}

struct EndFocusIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "End Focus Session"
    static let description = IntentDescription("Ends the focus session now and logs the minutes done so far.")

    init() {}

    @MainActor
    func perform() async throws -> some IntentResult {
        FocusControlBridge.handler?(.end)
        return .result()
    }
}

/// Control Center button: opens the app on the Focus tab and starts (or resumes) a session.
struct StartFocusControlIntent: AppIntent {
    static let title: LocalizedStringResource = "Start Focus"
    static let description = IntentDescription("Opens Habitizer and starts a focus session.")
    static let openAppWhenRun = true
    static let isDiscoverable = false

    init() {}

    @MainActor
    func perform() async throws -> some IntentResult {
        FocusControlBridge.handler?(.start)
        return .result()
    }
}
