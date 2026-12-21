//
//  CheckInSelfTest.swift
//  HabitTracking
//
//  Debug builds only: `-debugCheckInSelfTest YES` runs the check-in rules against a throwaway
//  in-memory store and prints PASS/FAIL lines to the console. Stand-in until there's a test target.
//

#if DEBUG
import Foundation
import SwiftData

@MainActor
enum CheckInSelfTest {
    static func run() {
        guard let container = try? ModelContainer(for: SharedStore.schema,
                                                  configurations: ModelConfiguration(isStoredInMemoryOnly: true)) else {
            print("SELFTEST FAIL could not make store"); return
        }
        let context = ModelContext(container)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date()).addingTimeInterval(12 * 3600)
        func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: today)! }
        var failures = 0
        var lines: [String] = []
        func check(_ name: String, _ ok: Bool) {
            lines.append("SELFTEST \(ok ? "PASS" : "FAIL") \(name)")
            if !ok { failures += 1 }
        }
        func make(_ name: String, type: HabitType, target: Int = 1) -> Habit {
            let h = Habit(name: name, type: type, targetValue: target, startDate: day(-30))
            h.status = .active
            context.insert(h)
            return h
        }

        // H-02: completing the same day twice doesn't double count
        let yes = make("Yes/no", type: .boolean)
        yes.completeToday(date: today)
        yes.completeToday(date: today)
        check("re-complete keeps one record", (yes.completions ?? []).count == 1)
        check("re-complete counts once", yes.totalCompletions == 1 && yes.totalAttempts == 1)
        HabitActions.toggleDone(yes, on: today)
        check("undo clears counters", yes.totalCompletions == 0 && (yes.completions ?? []).isEmpty)
        // Backfill yesterday + today → streak 2
        yes.completeToday(date: day(-1))
        yes.completeToday(date: today)
        check("backfill streak 2", yes.currentStreak == 2 && yes.totalCompletions == 2)
        // Legacy duplicates are merged on the next write
        let dup = HabitCompletion(habit: yes, date: today, value: 1, status: .completed, notes: "dup")
        yes.completions?.append(dup)
        HabitActions.setValue(yes, to: 1, on: today)
        check("duplicates merged", (yes.completions ?? []).filter { calendar.isDate($0.date, inSameDayAs: today) }.count == 1)

        // Counted: increments, reaching target, undo
        let water = make("Water", type: .numeric, target: 3)
        HabitActions.increment(water, on: today)
        HabitActions.increment(water, on: today)
        check("partial not done", !HabitActions.isDone(water, on: today) && water.totalCompletions == 0)
        HabitActions.increment(water, on: today)
        check("target reached done", HabitActions.isDone(water, on: today) && water.totalCompletions == 1)
        HabitActions.increment(water, by: -1, on: today)
        check("undo one back to partial", !HabitActions.isDone(water, on: today) && water.totalCompletions == 0
              && HabitActions.progress(water, on: today).value == 2)

        // H-03: focus minutes are per day
        let read = make("Read", type: .duration, target: 20)
        HabitActions.addFocusMinutes(25, to: read, on: day(-1))
        HabitActions.addFocusMinutes(1, to: read, on: today)
        check("yesterday done", HabitActions.isDone(read, on: day(-1)))
        check("1 min today not done", !HabitActions.isDone(read, on: today) && HabitActions.progress(read, on: today).value == 1)
        HabitActions.addFocusMinutes(19, to: read, on: today)
        check("20 min today done", HabitActions.isDone(read, on: today))

        // F-02: a skipped day doesn't break the streak
        let walk = make("Walk", type: .boolean)
        walk.completeToday(date: day(-3))
        HabitActions.setSkipped(walk, true, on: day(-2))
        walk.completeToday(date: day(-1))
        walk.completeToday(date: today)
        check("skip keeps streak", walk.currentStreak == 3)
        check("skip not counted as attempt", walk.totalAttempts == 3)
        let range = ReportRange(start: calendar.startOfDay(for: day(-3)), end: calendar.startOfDay(for: today))
        let stats = ReportStats.stats(for: walk, in: range)
        check("report: skipped not due", stats.due == 3 && stats.marks.contains(.skipped))
        check("skipRange counts open days", HabitActions.skipRange(walk, from: day(1), through: day(3)) == 3)
        HabitActions.setSkipped(walk, false, on: day(1))
        check("unskip removes record", !HabitActions.isSkipped(walk, on: day(1)))

        // F-01: note/mood don't change done state; clearing progress keeps the note
        HabitActions.setContext(water, note: "  ran out of glasses  ", mood: 2, on: today)
        let rec = HabitActions.completion(for: water, on: today)
        check("note trimmed + mood", rec?.notes == "ran out of glasses" && rec?.mood == 2)
        check("note keeps progress", HabitActions.progress(water, on: today).value == 2)
        HabitActions.setValue(water, to: 0, on: today)
        check("clear keeps note", HabitActions.completion(for: water, on: today)?.notes == "ran out of glasses"
              && water.totalAttempts == 0)
        HabitActions.setContext(water, note: nil, mood: nil, on: today)
        check("empty record removed", HabitActions.completion(for: water, on: today) == nil)

        // F-57: tags
        check("tags cleaned", Habit.cleanTags([" work", "Work", "", "health"]) == ["health", "work"])

        // H-NEW-1: schedules
        let weekly = make("Weekly any day", type: .boolean)
        weekly.frequency = .weekly
        check("weekly without days shows", weekly.isScheduledForDate(today))
        weekly.customFrequencyDays = [WeekDay(rawValue: calendar.component(.weekday, from: day(1)))!]
        check("weekly picked day only", !weekly.isScheduledForDate(today) && weekly.isScheduledForDate(day(1)))
        let monthly = make("Monthly 31", type: .boolean)
        monthly.frequency = .monthly
        monthly.monthlyDay = 31
        var feb = DateComponents(); feb.year = 2026; feb.month = 2; feb.day = 28; feb.hour = 12
        monthly.startDate = calendar.date(from: DateComponents(year: 2026, month: 1, day: 1))!
        check("monthly 31 → Feb 28", monthly.isScheduledForDate(calendar.date(from: feb)!))

        lines.append("SELFTEST DONE failures=\(failures)")
        let report = lines.joined(separator: "\n")
        print(report)
        try? report.write(to: URL.documentsDirectory.appending(path: "selftest.txt"), atomically: true, encoding: .utf8)
    }
}
#endif
