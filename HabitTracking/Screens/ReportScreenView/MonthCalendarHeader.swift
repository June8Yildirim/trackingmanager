//
//  MonthCalendarHeader.swift
//  HabitTracking
//
//  The top of Reports → Habits → Month: the newspaper date, the month as a calendar, and
//  beside it what's coming up. Tap a day to see that day; in a past month, the habits you did most.
//

import SwiftUI

struct MonthCalendarHeader: View {
    let habits: [Habit]
    let report: MonthReport
    @State private var pickedDay: Date?
    @State private var showingAddHabit = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private let calendar = Calendar.app
    private let red = Ink.tomato.color

    private var today: Date { calendar.startOfDay(for: Date()) }
    private var isCurrent: Bool { report.range.days.contains(today) }
    /// The day the date and the highlight follow; none in a past month until one is tapped.
    private var focusDay: Date? { pickedDay ?? (isCurrent ? today : nil) }

    /// Six whole weeks, so the card keeps its height from month to month.
    private var gridRange: ReportRange {
        let start = calendar.dateInterval(of: .weekOfYear, for: report.range.start)?.start ?? report.range.start
        return ReportRange(start: start, end: calendar.date(byAdding: .day, value: 41, to: start) ?? start)
    }

    var body: some View {
        let grid = gridRange
        let stats = ReportStats.habits(habits, in: grid).map { ReportStats.stats(for: $0, in: grid) }
        let card = HabitCalendarCard(range: grid, shownMonth: report.range.start, stats: stats, selected: focusDay) { day in
            // Tapping the chosen day again goes back to the month
            pickedDay = day == pickedDay || day == today ? nil : day
        }
        VStack(alignment: .leading, spacing: 12) {
            masthead
            Text(summary)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
            if dynamicTypeSize.isAccessibilitySize {
                card
                list
            } else {
                HStack(alignment: .top, spacing: 12) {
                    card.frame(minWidth: 196, maxWidth: 360).layoutPriority(1)
                    list
                        .frame(minWidth: 112, alignment: .leading)
                        .padding(.top, 10)
                }
            }
        }
        .onChange(of: report.range.start) { pickedDay = nil }
    }

    private var masthead: some View {
        let day = focusDay
        let first = report.range.start
        return CalendarMasthead(
            small: day.map { $0.formatted(.dateTime.month(.wide).day()) } ?? first.formatted(.dateTime.year()),
            big: day.map { $0.formatted(.dateTime.weekday(.abbreviated)) } ?? first.formatted(.dateTime.month(.abbreviated)),
            spoken: day.map { $0.formatted(.dateTime.weekday(.wide).month(.wide).day()) } ?? report.range.monthTitle,
            icon: "calendar",
            number: day.map { doneCount(on: $0) } ?? report.done,
            numberLabel: "Habits done",
            bigSize: 60)
    }

    private func doneCount(on day: Date) -> Int {
        habits.filter { $0.isActiveStatus && HabitActions.isDone($0, on: day) }.count
    }

    /// "Nothing done today · 3% this month, down from 29%"
    private var summary: String {
        guard report.due > 0 else { return "No habits due this month yet" }
        var parts: [String] = []
        if let day = focusDay, day <= today {
            let done = doneCount(on: day)
            let name = day == today ? "today" : "on \(day.formatted(.dateTime.month(.abbreviated).day()))"
            parts.append(done == 0 ? "Nothing done \(name)" : "\(done) done \(name)")
        }
        var month = "\(ReportStats.percent(report.rate)) \(isCurrent ? "this month" : "done")"
        if let previous = report.previousRate {
            let change = Int((report.rate * 100).rounded()) - Int((previous * 100).rounded())
            month += change == 0 ? ", same as the month before"
                : ", \(change > 0 ? "up" : "down") from \(ReportStats.percent(previous))"
        }
        return (parts + [month]).joined(separator: " · ")
    }

    // MARK: Beside the calendar

    private struct Entry: Identifiable {
        let habit: Habit
        let note: String
        let tint: Color
        var id: UUID { habit.id }
    }

    private var list: some View {
        let content = listContent
        return VStack(alignment: .leading, spacing: 14) {
            Text(content.title)
                .font(.caption.weight(.bold))
                .accessibilityAddTraits(.isHeader)
            if content.entries.isEmpty {
                Text("Nothing here.").font(.caption).foregroundStyle(.secondary)
            }
            ForEach(content.entries.prefix(4)) { entry in
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 5) {
                        Circle().fill(entry.tint).frame(width: 6, height: 6)
                        Text(entry.note).font(.caption).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.8)
                    }
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Image(systemName: entry.habit.icon).foregroundStyle(entry.habit.swiftUIColor)
                        Text(entry.habit.name.uppercased()).lineLimit(2).fixedSize(horizontal: false, vertical: true)
                    }
                    .font(.caption.weight(.bold))
                }
                .accessibilityElement(children: .combine)
            }
            if content.entries.count > 4 {
                Text("+\(content.entries.count - 4) more").font(.caption).foregroundStyle(.secondary)
            }
            if isCurrent {
                Button { showingAddHabit = true } label: {
                    HStack(spacing: 6) {
                        Text("Add")
                        Image(systemName: "square.and.pencil").foregroundStyle(red)
                    }
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .trailing)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Add habit")
            }
        }
        .sheet(isPresented: $showingAddHabit) { AddHabitView() }
    }

    private var listContent: (title: String, entries: [Entry]) {
        if let day = pickedDay {
            let title = day.formatted(.dateTime.month(.abbreviated).day()).uppercased() + ":"
            return (title, dayEntries(day))
        }
        if isCurrent { return ("NEXT HABITS:", nextEntries) }
        let top = report.stats.filter { $0.done > 0 }.sorted { ($0.done, $0.rate) > ($1.done, $1.rate) }
        return ("MOST DONE:", top.map {
            Entry(habit: $0.habit, note: "\($0.done) \($0.done == 1 ? "day" : "days")", tint: Ink.fern.color)
        })
    }

    private func dayEntries(_ day: Date) -> [Entry] {
        ordered.filter {
            calendar.startOfDay(for: $0.startDate) <= day
                && ($0.isScheduledForDate(day) || HabitActions.isDone($0, on: day))
        }
        .map { habit in
            if HabitActions.isDone(habit, on: day) { return Entry(habit: habit, note: "Done", tint: Ink.fern.color) }
            if HabitActions.isSkipped(habit, on: day) { return Entry(habit: habit, note: "Skipped", tint: .secondary) }
            return day > today ? Entry(habit: habit, note: timeText(habit), tint: .primary)
                               : Entry(habit: habit, note: "Missed", tint: red)
        }
    }

    /// Each habit's next open day, soonest first; what's still open today is marked red.
    private var nextEntries: [Entry] {
        let upcoming: [(habit: Habit, day: Date)] = ordered.compactMap { habit in
            for offset in 0...31 {
                guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { return nil }
                if habit.isScheduledForDate(day), !HabitActions.isDone(habit, on: day), !HabitActions.isSkipped(habit, on: day) {
                    return (habit, day)
                }
            }
            return nil
        }
        return upcoming
            .sorted { ($0.day, minutes($0.habit) ?? 1440) < ($1.day, minutes($1.habit) ?? 1440) }
            .map { item in
                let date = item.day == today ? "Today"
                    : item.day.formatted(.dateTime.month(.twoDigits).day(.twoDigits))
                return Entry(habit: item.habit, note: "\(date), \(timeText(item.habit))",
                             tint: item.day == today ? red : .primary)
            }
    }

    private var ordered: [Habit] {
        HabitOrdering.sorted(habits.filter(\.isActiveStatus), by: .custom, snapshots: [:])
    }

    private func minutes(_ habit: Habit) -> Int? {
        guard habit.isReminderEnabled, let time = habit.reminderTime else { return nil }
        let parts = calendar.dateComponents([.hour, .minute], from: time)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    private func timeText(_ habit: Habit) -> String {
        guard habit.isReminderEnabled, let time = habit.reminderTime else { return "any time" }
        return time.formatted(date: .omitted, time: .shortened)
    }
}
