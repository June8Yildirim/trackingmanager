//
//  HabitActions.swift
//  HabitTracking
//
//  Quick "log it" actions shared by the widget, notification actions and the app.
//

import Foundation
import SwiftData

enum HabitActions {
    /// The completion record for a habit on a given day, if any.
    static func completion(for habit: Habit, on date: Date, calendar: Calendar = .current) -> HabitCompletion? {
        (habit.completions ?? []).first { calendar.isDate($0.date, inSameDayAs: date) }
    }

    /// Whether the habit counts as done on the given day.
    static func isDone(_ habit: Habit, on date: Date = Date()) -> Bool {
        completion(for: habit, on: date)?.status == .completed
    }

    /// Progress toward today's target: e.g. (3, 8) for 3 of 8 glasses.
    static func progress(_ habit: Habit, on date: Date = Date()) -> (value: Int, target: Int) {
        let value = completion(for: habit, on: date)?.value ?? 0
        return (habit.type == .boolean ? (isDone(habit, on: date) ? 1 : 0) : value, max(1, habit.targetValue))
    }

    /// Duration habits need the in-app timer, so they can't be logged with a single tap.
    static func supportsQuickLog(_ habit: Habit) -> Bool {
        habit.type != .duration
    }

    /// One tap from a widget or notification:
    /// - yes/no habits toggle done ↔ not done
    /// - counted habits (glasses, pages…) add one, up to the target
    static func quickLog(_ habit: Habit, on date: Date = Date()) {
        let calendar = Calendar.current

        switch habit.type {
        case .boolean:
            if isDone(habit, on: date) {
                habit.completions?.removeAll { calendar.isDate($0.date, inSameDayAs: date) }
                habit.totalCompletions = max(0, habit.totalCompletions - 1)
                habit.totalAttempts = max(0, habit.totalAttempts - 1)
                habit.updateStreak()
            } else {
                habit.completeToday(date: date)
            }

        case .duration:
            return

        default:
            if let existing = completion(for: habit, on: date) {
                guard existing.status != .completed else { return }
                existing.value += 1
                if existing.value >= habit.targetValue {
                    existing.status = .completed
                    habit.totalCompletions += 1
                    habit.lastCompletedDate = date
                    habit.updateStreak()
                    habit.announceCompleted(on: date)
                } else {
                    existing.status = .partial
                }
            } else {
                habit.completeToday(value: 1, date: date)
            }
        }
        habit.updatedAt = Date()
    }

    /// Marks the habit fully done for the day (used by the notification "Done" action).
    static func markDone(_ habit: Habit, on date: Date = Date()) {
        guard !isDone(habit, on: date) else { return }
        habit.completeToday(value: habit.type == .boolean ? 1 : habit.targetValue, date: date)
    }

    /// Adds minutes from a finished focus session to a timed habit, completing it once the target is reached.
    static func addFocusMinutes(_ minutes: Int, to habit: Habit, on date: Date = Date()) {
        guard minutes > 0 else { return }
        habit.completedTime = (habit.completedTime ?? 0) + minutes
        if habit.type == .duration, (habit.completedTime ?? 0) >= habit.targetValue, !isDone(habit, on: date) {
            habit.completeToday(date: date)
        }
        habit.updatedAt = Date()
    }

    /// Finds a habit by its UUID string.
    static func habit(withID id: String, in context: ModelContext) -> Habit? {
        guard let uuid = UUID(uuidString: id) else { return nil }
        let descriptor = FetchDescriptor<Habit>(predicate: #Predicate { $0.id == uuid })
        return try? context.fetch(descriptor).first
    }
}
