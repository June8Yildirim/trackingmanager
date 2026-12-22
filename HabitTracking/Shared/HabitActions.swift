//
//  HabitActions.swift
//  HabitTracking
//
//  The one place check-ins are written. The app, the widget, notification actions,
//  Siri and the Focus timer all go through these functions, so a day always has at
//  most one record and the habit's counters and streak are recomputed from the
//  records after every change (audit H-02).
//

import Foundation
import SwiftData

enum HabitActions {
    // MARK: - Reading

    /// The completion record for a habit on a given day, if any.
    static func completion(for habit: Habit, on date: Date, calendar: Calendar = .current) -> HabitCompletion? {
        (habit.completions ?? []).first { calendar.isDate($0.date, inSameDayAs: date) }
    }

    /// Whether the habit counts as done on the given day.
    static func isDone(_ habit: Habit, on date: Date = Date()) -> Bool {
        completion(for: habit, on: date)?.status == .completed
    }

    /// Whether the day was deliberately skipped (vacation, sick day…).
    static func isSkipped(_ habit: Habit, on date: Date = Date()) -> Bool {
        completion(for: habit, on: date)?.status == .skipped
    }

    /// Progress toward the day's target: e.g. (3, 8) for 3 of 8 glasses, or minutes for timed habits.
    static func progress(_ habit: Habit, on date: Date = Date()) -> (value: Int, target: Int) {
        let record = completion(for: habit, on: date)
        let value = record?.status == .skipped ? 0 : (record?.value ?? 0)
        return (habit.type == .boolean ? (isDone(habit, on: date) ? 1 : 0) : value, max(1, habit.targetValue))
    }

    /// Duration habits need the in-app timer, so they can't be logged with a single tap.
    static func supportsQuickLog(_ habit: Habit) -> Bool {
        habit.type != .duration
    }

    // MARK: - Writing (the single write path)

    /// Sets the day's value. Yes/no habits: 1 = done, 0 = not done. Counted habits: the count.
    /// Timed habits: minutes. 0 clears the day's progress (a note or mood on it is kept).
    static func setValue(_ habit: Habit, to value: Int, on date: Date = Date()) {
        let wasDone = isDone(habit, on: date)
        let newValue = max(0, min(value, 99_999))
        let record = uniqueRecord(for: habit, on: date)

        if newValue == 0 {
            if let record {
                if record.hasContext {
                    record.value = 0
                    record.status = .partial
                } else {
                    delete(record, from: habit)
                }
            }
        } else {
            let status = status(for: habit, value: newValue)
            if let record {
                record.value = newValue
                record.status = status
            } else {
                insert(HabitCompletion(habit: habit, date: date, value: newValue, status: status), into: habit)
            }
        }
        finish(habit, wasDone: wasDone, on: date)
    }

    /// Yes/no habits: done ↔ not done. Other types: full target ↔ cleared.
    static func toggleDone(_ habit: Habit, on date: Date = Date()) {
        if isDone(habit, on: date) {
            setValue(habit, to: 0, on: date)
        } else {
            setValue(habit, to: fullValue(for: habit), on: date)
        }
    }

    /// Adds (or with a negative delta removes) units for counted habits, minutes for timed ones.
    static func increment(_ habit: Habit, by delta: Int = 1, on date: Date = Date()) {
        setValue(habit, to: progress(habit, on: date).value + delta, on: date)
    }

    /// Marks the day as skipped, or un-skips it. A skipped day neither counts as done nor as
    /// missed: it doesn't break the streak and isn't due in reports (F-02).
    static func setSkipped(_ habit: Habit, _ skipped: Bool, on date: Date = Date()) {
        let wasDone = isDone(habit, on: date)
        let record = uniqueRecord(for: habit, on: date)
        if skipped {
            if let record {
                record.value = 0
                record.status = .skipped
            } else {
                insert(HabitCompletion(habit: habit, date: date, value: 0, status: .skipped), into: habit)
            }
        } else if let record, record.status == .skipped {
            if record.hasContext {
                record.status = .partial
            } else {
                delete(record, from: habit)
            }
        }
        finish(habit, wasDone: wasDone, on: date)
    }

    /// Skips every scheduled day from `start` through `end` that isn't already done (vacation mode).
    /// - Returns: how many days were skipped.
    @discardableResult
    static func skipRange(_ habit: Habit, from start: Date, through end: Date) -> Int {
        let calendar = Calendar.current
        var day = calendar.startOfDay(for: min(start, end))
        let last = calendar.startOfDay(for: max(start, end))
        var count = 0
        while day <= last, count < 366 {
            if habit.isOnSchedule(day), !isDone(habit, on: day), !isSkipped(habit, on: day) {
                setSkipped(habit, true, on: calendar.date(byAdding: .hour, value: 12, to: day) ?? day)
                count += 1
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return count
    }

    /// Adds a note and/or mood (1–5) to the day's check-in without changing whether it's done (F-01).
    /// Empty note and nil mood remove the context; a record that then holds nothing is deleted.
    static func setContext(_ habit: Habit, note: String?, mood: Int?, on date: Date = Date()) {
        let wasDone = isDone(habit, on: date)
        let trimmed = note?.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanNote = (trimmed?.isEmpty ?? true) ? nil : trimmed
        let cleanMood = mood.map { min(5, max(1, $0)) }

        if let record = uniqueRecord(for: habit, on: date) {
            record.notes = cleanNote
            record.mood = cleanMood
            if !record.hasContext, record.status == .partial, record.value == 0 {
                delete(record, from: habit)
            }
        } else if cleanNote != nil || cleanMood != nil {
            insert(HabitCompletion(habit: habit, date: date, value: 0, status: .partial,
                                   notes: cleanNote, mood: cleanMood), into: habit)
        }
        finish(habit, wasDone: wasDone, on: date)
    }

    // MARK: - Shortcuts used by the widget, notifications and Focus

    /// One tap from a widget or notification:
    /// - yes/no habits toggle done ↔ not done
    /// - counted habits add one, up to the target
    static func quickLog(_ habit: Habit, on date: Date = Date()) {
        switch habit.type {
        case .boolean:
            toggleDone(habit, on: date)
        case .duration:
            return
        default:
            guard !isDone(habit, on: date) else { return }
            increment(habit, by: 1, on: date)
        }
    }

    /// Marks the habit fully done for the day (used by the notification "Done" action).
    static func markDone(_ habit: Habit, on date: Date = Date()) {
        guard !isDone(habit, on: date) else { return }
        setValue(habit, to: fullValue(for: habit), on: date)
    }

    /// Adds minutes from a finished focus session to that day's progress of a timed habit.
    /// Progress is per day, so minutes from earlier days never complete today (audit H-03).
    static func addFocusMinutes(_ minutes: Int, to habit: Habit, on date: Date = Date()) {
        guard minutes > 0, habit.type == .duration else { return }
        increment(habit, by: minutes, on: date)
    }

    /// Every active habit, A–Z. Before iOS 27 SwiftData can't filter on an enum: `#Predicate { $0.status == … }`
    /// compiles but throws `unsupportedPredicate` when fetched (seen on 26.2), so the filter runs here.
    static func activeHabits(in context: ModelContext) throws -> [Habit] {
        try context.fetch(FetchDescriptor<Habit>(sortBy: [SortDescriptor(\.name)])).filter { $0.status == .active }
    }

    /// Finds a habit by its UUID string.
    static func habit(withID id: String, in context: ModelContext) -> Habit? {
        guard let uuid = UUID(uuidString: id) else { return nil }
        let descriptor = FetchDescriptor<Habit>(predicate: #Predicate { $0.id == uuid })
        return try? context.fetch(descriptor).first
    }

    // MARK: - Counters

    /// Recomputes the stored counters from the actual records, so they can never drift.
    static func reconcile(_ habit: Habit) {
        let records = habit.completions ?? []
        let done = records.filter { $0.status == .completed }
        let attempts = records.filter { $0.status == .completed || ($0.status == .partial && $0.value > 0) }.count
        if habit.totalCompletions != done.count { habit.totalCompletions = done.count }
        if habit.totalAttempts != attempts { habit.totalAttempts = attempts }
        let last = done.map(\.date).max()
        if habit.lastCompletedDate != last { habit.lastCompletedDate = last }
        habit.updateStreak()
    }

    // MARK: - Private

    /// The value that counts as fully done for the day.
    static func fullValue(for habit: Habit) -> Int {
        habit.type == .boolean ? 1 : max(1, habit.targetValue)
    }

    private static func status(for habit: Habit, value: Int) -> CompletionStatus {
        value >= fullValue(for: habit) ? .completed : .partial
    }

    /// Returns the day's record, merging and deleting any duplicates left by older versions.
    private static func uniqueRecord(for habit: Habit, on date: Date) -> HabitCompletion? {
        let calendar = Calendar.current
        let sameDay = (habit.completions ?? [])
            .filter { calendar.isDate($0.date, inSameDayAs: date) }
            .sorted { $0.date < $1.date }
        guard var keep = sameDay.first else { return nil }
        if sameDay.count > 1 {
            // Prefer a completed record, then the highest value
            keep = sameDay.max { lhs, rhs in
                (lhs.status == .completed ? 1 : 0, lhs.value) < (rhs.status == .completed ? 1 : 0, rhs.value)
            } ?? keep
            for extra in sameDay where extra !== keep {
                if keep.notes == nil { keep.notes = extra.notes }
                if keep.mood == nil { keep.mood = extra.mood }
                delete(extra, from: habit)
            }
        }
        return keep
    }

    private static func insert(_ record: HabitCompletion, into habit: Habit) {
        if habit.completions == nil { habit.completions = [] }
        habit.completions?.append(record)
    }

    private static func delete(_ record: HabitCompletion, from habit: Habit) {
        habit.completions?.removeAll { $0 === record }
        habit.modelContext?.delete(record)
    }

    private static func finish(_ habit: Habit, wasDone: Bool, on date: Date) {
        reconcile(habit)
        habit.updatedAt = Date()
        if !wasDone, isDone(habit, on: date) { habit.announceCompleted(on: date) }
    }
}

extension HabitCompletion {
    /// True when the record carries a note or a mood worth keeping.
    var hasContext: Bool {
        !(notes?.isEmpty ?? true) || mood != nil
    }
}
