//
//  ReportStats.swift
//  HabitTracking
//
//  The numbers behind the Week, Month and Mood reports: what was due each day, what got
//  done, streaks inside a period, and how habits line up with good mood days.
//

import SwiftUI

/// One habit on one day.
enum DayMark {
    case done, missed, today, notDue, future
    /// Deliberately skipped (vacation, sick day): neither done nor missed, not due (F-02).
    case skipped
}

/// A date range (whole days) plus helpers to walk it.
struct ReportRange {
    let start: Date      // first day, start of day
    let end: Date        // last day, start of day
    let calendar: Calendar = .app

    var days: [Date] {
        var result: [Date] = []
        var day = start
        while day <= end {
            result.append(day)
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return result
    }

    static func week(offset: Int, calendar: Calendar = .app) -> ReportRange {
        let today = calendar.startOfDay(for: Date())
        let base = calendar.date(byAdding: .weekOfYear, value: offset, to: today) ?? today
        let interval = calendar.dateInterval(of: .weekOfYear, for: base)!
        let last = calendar.date(byAdding: .day, value: -1, to: interval.end)!
        return ReportRange(start: interval.start, end: calendar.startOfDay(for: last))
    }

    static func month(offset: Int, calendar: Calendar = .app) -> ReportRange {
        let today = calendar.startOfDay(for: Date())
        let base = calendar.date(byAdding: .month, value: offset, to: today) ?? today
        let interval = calendar.dateInterval(of: .month, for: base)!
        let last = calendar.date(byAdding: .day, value: -1, to: interval.end)!
        return ReportRange(start: interval.start, end: calendar.startOfDay(for: last))
    }

    /// "13–19 December", "28 Nov – 4 Dec".
    var weekTitle: String {
        if start == end { return start.formatted(.dateTime.month(.wide).day()) }
        let sameMonth = calendar.isDate(start, equalTo: end, toGranularity: .month)
        if sameMonth {
            return "\(start.formatted(.dateTime.month(.wide))) \(calendar.component(.day, from: start))–\(calendar.component(.day, from: end))"
        }
        return "\(start.formatted(.dateTime.day().month(.abbreviated))) – \(end.formatted(.dateTime.day().month(.abbreviated)))"
    }

    var monthTitle: String { start.formatted(.dateTime.month(.wide).year()) }
}

/// Per-habit figures over a range.
struct HabitPeriodStats: Identifiable {
    let habit: Habit
    let marks: [DayMark]          // one per day of the range
    let done: Int
    let due: Int                  // days it was due, up to today
    let dueAllRange: Int          // days it's due in the whole range
    let missedInARow: Int         // misses ending at the latest due day
    let bestRunInRange: Int

    var id: UUID { habit.id }
    var rate: Double { due > 0 ? Double(done) / Double(due) : (done > 0 ? 1 : 0) }
}

enum ReportStats {
    /// Active habits that existed at some point in the range.
    static func habits(_ all: [Habit], in range: ReportRange) -> [Habit] {
        all.filter { $0.isActiveStatus && Calendar.app.startOfDay(for: $0.startDate) <= range.end }
    }

    static func stats(for habit: Habit, in range: ReportRange, doneDays: Set<Date>? = nil) -> HabitPeriodStats {
        let calendar = range.calendar
        let today = calendar.startOfDay(for: Date())
        let done = doneDays ?? habit.doneDays
        let skipped = habit.skippedDays
        // Habits like "3× a week" have no fixed days: count the target as what's due
        let hasFixedDays = range.days.contains { habit.isOnSchedule($0) }
        var marks: [DayMark] = []
        var doneCount = 0, due = 0, dueAll = 0
        var run = 0, bestRun = 0
        for day in range.days {
            let isDone = done.contains(day)
            if isDone { doneCount += 1; run += 1; bestRun = max(bestRun, run) }
            if !isDone, skipped.contains(day) {
                // A skipped day is not due and doesn't end a run
                marks.append(.skipped)
                continue
            }
            let scheduled = hasFixedDays ? habit.isOnSchedule(day) : false
            if scheduled { dueAll += 1 }
            if day > today {
                marks.append(scheduled ? .future : .notDue)
                continue
            }
            if isDone {
                marks.append(.done)
                if scheduled { due += 1 }
            } else if scheduled {
                if day == today {
                    marks.append(.today)
                } else {
                    marks.append(.missed)
                    due += 1
                    run = 0
                }
            } else {
                marks.append(day == today ? .today : .notDue)
            }
        }
        if !hasFixedDays {
            // "3× a week" habits are due their target each week; others once a week
            let perWeek = habit.type == .periodic ? min(max(habit.targetValue, 1), 7) : 1
            let weeks = max(1, Int((Double(range.days.count) / 7).rounded(.up)))
            dueAll = perWeek * weeks
            // Up to today: the weeks begun so far
            let elapsed = range.days.filter { $0 <= today }.count
            due = elapsed == 0 ? 0 : min(dueAll, perWeek * max(1, Int((Double(elapsed) / 7).rounded(.up))))
        }
        // Misses in a row, counted back from the latest due day (today doesn't count yet)
        var inARow = 0
        for mark in marks.reversed() {
            if mark == .missed { inARow += 1 } else if mark == .done { break }
        }
        return HabitPeriodStats(habit: habit, marks: marks, done: doneCount, due: due, dueAllRange: dueAll,
                                missedInARow: inARow, bestRunInRange: bestRun)
    }

    /// Done and due across all habits for one day (due counts only up to today).
    static func dayTotals(_ stats: [HabitPeriodStats], dayIndex: Int) -> (done: Int, due: Int) {
        var done = 0, due = 0
        for s in stats {
            switch s.marks[dayIndex] {
            case .done: done += 1; due += 1
            case .missed: due += 1
            case .today: due += 1
            default: break
            }
        }
        return (done, due)
    }

    static func percent(_ value: Double) -> String { "\(Int((value * 100).rounded()))%" }
}

// MARK: - Shared pieces

/// "S M T W T F S" letters for a range's days.
func weekdayLetter(_ date: Date) -> String {
    String(date.formatted(.dateTime.weekday(.narrow)))
}

/// A habit's 7-day squares: done filled, missed tinted, today outlined, not due a dot.
struct DayMarksRow: View {
    let marks: [DayMark]
    let days: [Date]
    let color: Color
    var size: CGFloat = 13
    var wide = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: wide ? 6 : 4) {
                ForEach(Array(days.enumerated()), id: \.offset) { index, day in
                    Text(weekdayLetter(day))
                        .font(.system(size: 9, weight: Calendar.app.isDateInToday(day) ? .bold : .medium))
                        .foregroundStyle(.secondary)
                        .frame(width: wide ? nil : size, alignment: .center)
                        .frame(maxWidth: wide ? .infinity : nil)
                }
            }
            HStack(spacing: wide ? 6 : 4) {
                ForEach(Array(marks.enumerated()), id: \.offset) { _, mark in
                    cell(mark)
                        .frame(width: wide ? nil : size, height: wide ? size * 1.5 : size)
                        .frame(maxWidth: wide ? .infinity : nil)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    private var accessibilitySummary: String {
        let skipped = marks.filter { $0 == .skipped }.count
        var text = "Done \(marks.filter { $0 == .done }.count) days, missed \(marks.filter { $0 == .missed }.count)"
        if skipped > 0 { text += ", skipped \(skipped)" }
        return text
    }

    @ViewBuilder
    private func cell(_ mark: DayMark) -> some View {
        let shape = RoundedRectangle(cornerRadius: 3, style: .continuous)
        switch mark {
        case .done: shape.fill(color)
        case .missed: shape.fill(color.opacity(0.22))
        case .today: shape.strokeBorder(color, lineWidth: 1.5)
        case .future: shape.strokeBorder(color.opacity(0.25), lineWidth: 1)
        case .notDue:
            Circle().fill(Color.secondary.opacity(0.45)).frame(width: 3, height: 3)
        case .skipped:
            Image(systemName: "minus")
                .font(.system(size: 7, weight: .bold))
                .foregroundStyle(Color.secondary.opacity(0.7))
        }
    }
}

/// The report's headline in the app's serif voice.
struct ReportHeadline: View {
    let title: String
    let subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(.title2, design: .serif).weight(.bold))
                .fixedSize(horizontal: false, vertical: true)
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Section label, e.g. "Going well", "Slipping".
struct ReportSectionTitle: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.headline)
            .padding(.top, 6)
            .accessibilityAddTraits(.isHeader)
    }
}
