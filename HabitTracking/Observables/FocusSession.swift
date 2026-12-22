//
//  FocusSession.swift
//  HabitTracking
//
//  The focus timer: Pomodoro phases, the Live Activity, notifications, background sound and
//  logging. Kept outside any screen and saved to UserDefaults, so a session keeps running when
//  the app is closed or killed, and its minutes are still logged when it finishes while away.
//

import ActivityKit
import Foundation
import Observation
import SwiftData
import UIKit
import UserNotifications
import WidgetKit

nonisolated enum FocusPhase: String, Codable {
    case focus, shortBreak, longBreak

    var isBreak: Bool { self != .focus }

    var title: String {
        switch self {
        case .focus: "Focus"
        case .shortBreak: "Short break"
        case .longBreak: "Long break"
        }
    }

    var icon: String {
        switch self {
        case .focus: "timer"
        case .shortBreak: "cup.and.saucer.fill"
        case .longBreak: "figure.walk"
        }
    }
}

@MainActor
@Observable
final class FocusSession {
    static let shared = FocusSession()

    private(set) var phase: FocusPhase = .focus
    /// Focus round within the current cycle, from 1.
    private(set) var round = 1
    /// When the running countdown reaches zero; nil when not running.
    private(set) var endDate: Date?
    /// Seconds left in a paused phase; nil when nothing is paused.
    private(set) var pausedRemaining: Int?
    /// Focus length the user set. Shown again after a session finishes or is reset.
    private(set) var plannedSeconds = 25 * 60
    /// Timed habit that focus minutes count toward (nil = plain timer).
    var focusHabitID: UUID? { didSet { save() } }
    /// Result of the last finished focus phase, shown under the habit menu. Not saved.
    var lastLogMessage: String?
    /// A just-finished session waiting for "What did you work on?".
    var pendingNoteRecordID: UUID? { didSet { save() } }
    /// Goes up each time a phase finishes while the app is open, for the screen's haptic.
    private(set) var finishCount = 0

    @ObservationIgnored private var accumulatedSeconds = 0
    /// Time added to the current phase with "Add 2 min".
    private var extraSeconds = 0
    @ObservationIgnored private var segmentStart: Date?
    @ObservationIgnored private var sessionStart: Date?
    @ObservationIgnored private var activity: Activity<FocusActivityAttributes>?
    @ObservationIgnored private var isLoading = false
    @ObservationIgnored private let settings = FocusSettings.shared
    @ObservationIgnored private let history = FocusHistory.shared

    private static let storageKey = "focusSession.v2"
    private static let notificationIDs = (0..<10).map { "focus.phaseEnd.\($0)" }
    /// Reminder chimes during a focus round ("30 minutes in").
    private static let intervalIDs = (0..<12).map { "focus.interval.\($0)" }
    /// Pending-notification slots the timer may use at once (phase ends + interval chimes).
    /// Habit reminders budget around this so the total stays under iOS's limit of 64.
    nonisolated static let reservedNotificationSlots = 10 + 12
    /// Live Activity colour meaning "no habit": the widget draws it as the timer's cyan.
    private static let plainTimerHex = "#8FE3FF"

    var isRunning: Bool { endDate != nil }
    var isPaused: Bool { pausedRemaining != nil }
    /// Running, or paused part-way through.
    var isMidSession: Bool { isRunning || isPaused }
    var rounds: Int { max(1, settings.roundsBeforeLongBreak) }

    private var context: ModelContext { ModelContainer.shared.mainContext }

    var focusHabit: Habit? {
        focusHabitID.flatMap { HabitActions.habit(withID: $0.uuidString, in: context) }
    }

    private init() {
        load()
        let live = Activity<FocusActivityAttributes>.activities.filter { $0.activityState == .active }
        if isMidSession {
            // Reattach to the Lock Screen activity this session started before the app was killed
            activity = live.first
        } else {
            for stale in live { Task { await stale.end(nil, dismissalPolicy: .immediate) } }
        }
    }

    // MARK: Reading

    func length(of phase: FocusPhase) -> Int {
        let base = switch phase {
        case .focus: plannedSeconds
        case .shortBreak: settings.shortBreakMinutes * 60
        case .longBreak: settings.longBreakMinutes * 60
        }
        return base + (phase == self.phase ? extraSeconds : 0)
    }

    /// Adds time to the current phase ("Add 2 min" on a break), running, paused or not yet started.
    func addTime(_ seconds: Int) {
        extraSeconds += seconds
        if let endDate {
            self.endDate = endDate.addingTimeInterval(TimeInterval(seconds))
            save()
            scheduleNotifications()
            updateLiveActivity()
        } else if let pausedRemaining {
            self.pausedRemaining = pausedRemaining + seconds
            save()
            updateLiveActivity()
        } else {
            save()
        }
    }

    /// Ends the break and starts the next focus round right away.
    func startNextRound() {
        if phase.isBreak { skipBreak() }
        start()
    }

    /// Seconds to show on the dial.
    func remaining(at now: Date = Date()) -> Int {
        if let endDate { return max(0, Int(ceil(endDate.timeIntervalSince(now)))) }
        return pausedRemaining ?? length(of: phase)
    }

    /// Share of the current phase still to run, 0...1.
    func remainingFraction(at now: Date = Date()) -> Double {
        let total = length(of: phase)
        guard total > 0 else { return 0 }
        return min(1, Double(remaining(at: now)) / Double(total))
    }

    // MARK: Controls

    /// The user picked a new focus length: a paused session is dropped and the next one starts fresh.
    func setDuration(_ seconds: Int) {
        guard !isRunning else { return }
        let dropsPaused = isPaused
        phase = .focus
        extraSeconds = 0
        pausedRemaining = nil
        accumulatedSeconds = 0
        sessionStart = nil
        plannedSeconds = max(0, seconds)
        save()
        if dropsPaused { endLiveActivity(completed: false) }
    }

    /// Starts the current phase, or resumes it when paused.
    func start() {
        guard !isRunning else { return }
        let total = pausedRemaining ?? length(of: phase)
        guard total > 0 else { return }
        let now = Date()
        let resuming = isPaused
        if !resuming {
            accumulatedSeconds = 0
            if phase == .focus { sessionStart = now }
        }
        pausedRemaining = nil
        lastLogMessage = nil
        segmentStart = now
        endDate = now.addingTimeInterval(TimeInterval(total))
        save()
        scheduleNotifications()
        if resuming, activity != nil { updateLiveActivity() } else { startLiveActivity() }
        syncAmbient()
    }

    func pause() {
        guard let endDate else { return }
        if let segmentStart, phase == .focus {
            accumulatedSeconds += Int(Date().timeIntervalSince(segmentStart))
        }
        pausedRemaining = max(1, Int(ceil(endDate.timeIntervalSinceNow)))
        self.endDate = nil
        segmentStart = nil
        save()
        cancelNotifications()
        updateLiveActivity()
        syncAmbient()
    }

    /// Throws the session away and goes back to the start of a cycle.
    func reset() {
        cancelNotifications()
        endDate = nil
        segmentStart = nil
        pausedRemaining = nil
        accumulatedSeconds = 0
        sessionStart = nil
        phase = .focus
        round = 1
        extraSeconds = 0
        lastLogMessage = nil
        save()
        endLiveActivity(completed: false)
        syncAmbient()
    }

    /// Ends the session now, logging the focus time done so far (a minute or more).
    func endEarly() {
        var message: String?
        if phase == .focus, isMidSession {
            var seconds = accumulatedSeconds
            if let segmentStart { seconds += Int(Date().timeIntervalSince(segmentStart)) }
            if seconds >= 60 {
                recordFocus(seconds: seconds, end: Date(), askForNote: settings.askForNotes)
                message = lastLogMessage
            }
        }
        reset()
        lastLogMessage = message
    }

    /// Leaves a break early and gets the next focus round ready.
    func skipBreak() {
        guard phase.isBreak else { return }
        cancelNotifications()
        endDate = nil
        segmentStart = nil
        pausedRemaining = nil
        let (next, nextRound) = nextPhase(after: phase, round: round)
        phase = next
        round = nextRound
        extraSeconds = 0
        save()
        endLiveActivity(completed: false)
        syncAmbient()
    }

    /// Pomodoro mode was turned on or off.
    func cyclesSettingChanged() {
        guard !isMidSession else { return }
        phase = .focus
        round = 1
        save()
    }

    /// Siri, Shortcuts, Control Center and Focus filters: start focus now, optionally for a set
    /// time and habit. With neither given, a paused session is resumed.
    func startFromShortcut(minutes: Int?, habitID: UUID?) {
        completeIfDue()
        guard !isRunning else { return }
        if isPaused, minutes == nil, habitID == nil {
            start()
            return
        }
        if isMidSession || phase.isBreak { reset() }
        if let habitID { focusHabitID = habitID }
        if let minutes { setDuration(min(max(1, minutes), 23 * 60) * 60) }
        start()
    }

    #if DEBUG
    /// Ad recordings: jumps the running timer ahead, as if `seconds` more had passed.
    func debugFastForward(by seconds: Int) {
        guard let end = endDate else { return }
        let jump = TimeInterval(min(seconds, max(0, remaining() - 2)))
        endDate = end.addingTimeInterval(-jump)
        segmentStart = segmentStart?.addingTimeInterval(-jump)
        sessionStart = sessionStart?.addingTimeInterval(-jump)
    }
    #endif

    /// Hooks up the Lock Screen, Dynamic Island and Control Center buttons.
    func installControlHandler() {
        FocusControlBridge.handler = { action in
            let session = FocusSession.shared
            session.completeIfDue()
            switch action {
            case .pause: session.pause()
            case .resume: session.start()
            case .end: session.endEarly()
            case .start:
                AppRouter.shared.openFocusTimer()
                session.startFromShortcut(minutes: nil, habitID: nil)
            }
        }
    }

    // MARK: Finishing phases

    private func nextPhase(after phase: FocusPhase, round: Int) -> (FocusPhase, Int) {
        guard settings.cyclesEnabled else { return (.focus, 1) }
        switch phase {
        case .focus: return round >= rounds ? (.longBreak, round) : (.shortBreak, round)
        case .shortBreak: return (.focus, round + 1)
        case .longBreak: return (.focus, 1)
        }
    }

    /// Whether `next` starts on its own after `previous`. A cycle never runs past its long break,
    /// so an unattended timer can't keep logging focus rounds.
    private func autoStarts(_ next: FocusPhase, after previous: FocusPhase) -> Bool {
        guard settings.cyclesEnabled else { return false }
        if next.isBreak { return settings.autoStartBreaks }
        return settings.autoStartFocus && previous != .longBreak
    }

    /// Finishes every phase whose end has passed (several, if the app was away while phases
    /// started on their own), logging focus minutes. Returns true when anything finished.
    @discardableResult
    func completeIfDue() -> Bool {
        var finished = false
        while let end = endDate, end <= Date() {
            finished = true
            let ended = phase
            if ended == .focus {
                let segment = segmentStart.map { Int(end.timeIntervalSince($0).rounded()) } ?? 0
                recordFocus(seconds: accumulatedSeconds + segment, end: end, askForNote: settings.askForNotes)
            }
            let (next, nextRound) = nextPhase(after: ended, round: round)
            phase = next
            round = nextRound
            extraSeconds = 0
            endDate = nil
            segmentStart = nil
            pausedRemaining = nil
            accumulatedSeconds = 0
            sessionStart = nil
            if autoStarts(next, after: ended), length(of: next) > 0 {
                // Chain from the moment the last phase ended, so time away is accounted for
                segmentStart = end
                endDate = end.addingTimeInterval(TimeInterval(length(of: next)))
                if next == .focus { sessionStart = end }
            }
        }
        guard finished else { return false }
        save()
        let isActive = UIApplication.shared.applicationState == .active
        if isActive {
            FocusSoundPlayer.shared.playEnd(settings.endSound)
            finishCount += 1
        }
        if isRunning {
            // A new activity can only be started from the foreground; otherwise move the current one on
            if isActive || activity == nil { startLiveActivity() } else { updateLiveActivity() }
            scheduleNotifications()
        } else {
            endLiveActivity(completed: true)
        }
        syncAmbient()
        return true
    }

    private func recordFocus(seconds: Int, end: Date, askForNote: Bool) {
        let habit = focusHabit
        let record = FocusRecord(start: sessionStart ?? end.addingTimeInterval(-TimeInterval(seconds)),
                                 end: end, seconds: seconds, habitID: habit?.id, habitName: habit?.name)
        history.add(record)
        if askForNote { pendingNoteRecordID = record.id }

        let minutes = Int((Double(seconds) / 60).rounded())
        guard let habit, minutes > 0 else {
            lastLogMessage = minutes > 0 ? "Logged \(minutes) min of focus." : nil
            return
        }
        let wasDone = HabitActions.isDone(habit)
        HabitActions.addFocusMinutes(minutes, to: habit)
        try? context.save()
        WidgetCenter.shared.reloadAllTimelines()
        lastLogMessage = !wasDone && HabitActions.isDone(habit)
            ? "Added \(minutes) min to \(habit.name). Goal reached! 🎉"
            : "Added \(minutes) min to \(habit.name)."
    }

    // MARK: Background sound

    /// Plays the background sound during running focus phases only.
    func syncAmbient() {
        let on = isRunning && phase == .focus
        FocusSoundPlayer.shared.setAmbient(on ? settings.ambient : .off,
                                           volume: Float(settings.ambientVolume),
                                           track: settings.musicTrack)
    }

    // MARK: Notifications

    /// One notification for the end of the running phase, plus one for each phase that will start
    /// on its own after it, so the user hears every change even with the app closed.
    private func scheduleNotifications() {
        guard var end = endDate else { return }
        var items: [(date: Date, title: String, body: String)] = []
        var p = phase, r = round
        let habitName = focusHabit?.name
        for _ in Self.notificationIDs.indices {
            let (next, nextRound) = nextPhase(after: p, round: r)
            items.append(notificationText(ended: p, next: next, nextRound: nextRound, habitName: habitName, at: end))
            guard autoStarts(next, after: p), length(of: next) > 0 else { break }
            end = end.addingTimeInterval(TimeInterval(length(of: next)))
            p = next
            r = nextRound
        }

        let center = UNUserNotificationCenter.current()
        let sound = FocusSoundPlayer.shared.notificationSound(settings.endSound)
        let reminders = intervalReminders()
        let expectedEnd = endDate
        #if DEBUG
        // Ad recordings: never pop the notification permission alert over the footage
        if AdDemo.isActive { return }
        #endif
        Task {
            let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
            // Skip if the timer was paused or restarted while permission was being asked for
            guard granted, self.endDate == expectedEnd else { return }
            center.removePendingNotificationRequests(withIdentifiers: Self.notificationIDs)
            for (id, item) in zip(Self.notificationIDs, items) {
                let interval = item.date.timeIntervalSinceNow
                guard interval > 0 else { continue }
                let content = UNMutableNotificationContent()
                content.title = item.title
                content.body = item.body
                content.sound = sound
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
                try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
            }

            center.removePendingNotificationRequests(withIdentifiers: Self.intervalIDs)
            for (id, item) in zip(Self.intervalIDs, reminders) {
                let interval = item.date.timeIntervalSinceNow
                guard interval > 0 else { continue }
                let content = UNMutableNotificationContent()
                content.title = item.title
                content.body = item.body
                // Chimes even when the end sound is set to None, since a silent reminder is pointless.
                content.sound = sound ?? .default
                content.interruptionLevel = .active
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
                try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
            }
        }
    }

    /// A chime every `intervalMinutes` of focus in the running round, counted from the start of
    /// the round (pauses don't count), skipping any that would land on the round's end.
    private func intervalReminders() -> [(date: Date, title: String, body: String)] {
        let step = settings.intervalMinutes * 60
        guard step > 0, phase == .focus, let endDate, let segmentStart else { return [] }
        let now = Date()
        let elapsed = accumulatedSeconds + Int(now.timeIntervalSince(segmentStart))
        let habitName = focusHabit?.name
        var items: [(date: Date, title: String, body: String)] = []
        var mark = (elapsed / step + 1) * step
        while items.count < Self.intervalIDs.count {
            let date = now.addingTimeInterval(TimeInterval(mark - elapsed))
            let left = Int(endDate.timeIntervalSince(date))
            guard left >= 60 else { break }
            let lead = habitName.map { "\($0) · " } ?? ""
            items.append((date, "\(Self.spoken(mark)) of focus", "\(lead)\(Self.spoken(left)) left. Keep going!"))
            mark += step
        }
        return items
    }

    /// "30 minutes", "1 hour", "1 hour 30 minutes".
    private static func spoken(_ seconds: Int) -> String {
        let minutes = Int((Double(seconds) / 60).rounded())
        let h = minutes / 60, m = minutes % 60
        let hours = h == 0 ? nil : (h == 1 ? "1 hour" : "\(h) hours")
        let mins = m == 0 ? nil : (m == 1 ? "1 minute" : "\(m) minutes")
        return [hours, mins].compactMap { $0 }.joined(separator: " ")
    }

    /// The interval setting changed: reschedule the running round's chimes.
    func intervalSettingChanged() {
        if isRunning { scheduleNotifications() } else { cancelNotifications() }
    }

    private func notificationText(ended: FocusPhase, next: FocusPhase, nextRound: Int,
                                  habitName: String?, at date: Date) -> (date: Date, title: String, body: String) {
        switch ended {
        case .focus:
            let well = habitName.map { "Nice work on \($0)." } ?? "Nice work."
            let then = next.isBreak ? " Time for a \(next.title.lowercased())." : " Time for a break!"
            return (date, "Focus session complete", well + then)
        case .shortBreak, .longBreak:
            return (date, "Break's over", settings.cyclesEnabled ? "Ready for round \(nextRound)?" : "Ready to focus again?")
        }
    }

    private func cancelNotifications() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: Self.notificationIDs + Self.intervalIDs)
    }

    // MARK: Live Activity

    private func activityState(complete: Bool = false) -> FocusActivityAttributes.ContentState {
        let showsRound = settings.cyclesEnabled && phase == .focus
        if let pausedRemaining {
            return .init(endDate: Date().addingTimeInterval(TimeInterval(pausedRemaining)),
                         pausedRemaining: pausedRemaining,
                         round: showsRound ? round : nil, rounds: showsRound ? rounds : nil)
        }
        return .init(endDate: endDate ?? Date(), isComplete: complete,
                     round: showsRound ? round : nil, rounds: showsRound ? rounds : nil)
    }

    private func startLiveActivity() {
        for running in Activity<FocusActivityAttributes>.activities {
            Task { await running.end(nil, dismissalPolicy: .immediate) }
        }
        activity = nil
        guard isRunning, ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let habit = phase == .focus ? focusHabit : nil
        let attributes = FocusActivityAttributes(
            title: phase == .focus ? (habit?.name ?? "Focus") : phase.title,
            icon: phase == .focus ? (habit?.icon ?? "timer") : phase.icon,
            colorHex: habit?.colorHex ?? Self.plainTimerHex,
            totalSeconds: length(of: phase)
        )
        let content = ActivityContent(state: activityState(), staleDate: endDate)
        do {
            activity = try Activity.request(attributes: attributes, content: content)
        } catch {
            print("❌ Couldn't start focus Live Activity: \(error)")
        }
    }

    private func updateLiveActivity() {
        guard let activity else { return }
        let content = ActivityContent(state: activityState(), staleDate: endDate)
        Task { await activity.update(content) }
    }

    private func endLiveActivity(completed: Bool) {
        guard let activity else { return }
        self.activity = nil
        let content = ActivityContent(state: activityState(complete: completed), staleDate: nil)
        Task {
            // A finished session stays on the Lock Screen for a few minutes; a dropped one goes at once
            await activity.end(content, dismissalPolicy: completed ? .after(Date().addingTimeInterval(5 * 60)) : .immediate)
        }
    }

    // MARK: Saving

    private struct Stored: Codable {
        var phase: FocusPhase
        var round: Int
        var endDate: Date?
        var pausedRemaining: Int?
        var plannedSeconds: Int
        var accumulatedSeconds: Int
        var segmentStart: Date?
        var sessionStart: Date?
        var focusHabitID: UUID?
        var pendingNoteRecordID: UUID?
        var extraSeconds: Int?
    }

    private func save() {
        guard !isLoading else { return }
        let stored = Stored(phase: phase, round: round, endDate: endDate, pausedRemaining: pausedRemaining,
                            plannedSeconds: plannedSeconds, accumulatedSeconds: accumulatedSeconds,
                            segmentStart: segmentStart, sessionStart: sessionStart,
                            focusHabitID: focusHabitID, pendingNoteRecordID: pendingNoteRecordID,
                            extraSeconds: extraSeconds)
        if let data = try? JSONEncoder().encode(stored) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: Self.storageKey),
              let stored = try? JSONDecoder().decode(Stored.self, from: data) else { return }
        isLoading = true
        defer { isLoading = false }
        phase = stored.phase
        round = stored.round
        endDate = stored.endDate
        pausedRemaining = stored.pausedRemaining
        plannedSeconds = stored.plannedSeconds
        accumulatedSeconds = stored.accumulatedSeconds
        segmentStart = stored.segmentStart
        sessionStart = stored.sessionStart
        focusHabitID = stored.focusHabitID
        pendingNoteRecordID = stored.pendingNoteRecordID
        extraSeconds = stored.extraSeconds ?? 0
    }
}
