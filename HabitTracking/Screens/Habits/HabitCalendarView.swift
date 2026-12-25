//
//  HabitCalendarView.swift
//  HabitTracking
//
//  The Habits tab's Week and Month views: a newspaper-style date, a small calendar whose days
//  fill in as habits get done, and the chosen day's habits beside it. Tap a day to see it,
//  tap a habit to check it off on that day.
//

import SwiftUI

enum HabitsViewMode: String, CaseIterable, Identifiable {
    case day, week, month
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
}

struct HabitCalendarView: View {
    let habits: [Habit]
    let showsWholeMonth: Bool
    let onToggle: (Habit, Date) -> Void
    let onTimer: (Habit) -> Void
    let onEdit: (Habit) -> Void
    let onAdd: () -> Void
    let onShowAll: () -> Void

    /// nil = today, so the view moves on by itself at midnight.
    @State private var pickedDay: Date?
    /// How many weeks or months the calendar is away from the current one.
    @State private var offset = 0
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private let calendar = Calendar.app
    private let red = Ink.tomato.color

    private var today: Date { calendar.startOfDay(for: Date()) }
    private var selected: Date { pickedDay ?? today }

    var body: some View {
        let range = visibleRange
        let stats = ReportStats.habits(habits, in: range).map { ReportStats.stats(for: $0, in: range) }
        let list = dayHabits
        VStack(alignment: .leading, spacing: 14) {
            CalendarMasthead(small: selected.formatted(.dateTime.month(.wide).day()),
                             big: selected.formatted(.dateTime.weekday(.abbreviated)),
                             spoken: selected.formatted(.dateTime.weekday(.wide).month(.wide).day()),
                             icon: "flame", number: bestStreak, numberLabel: "Best current streak in days")
            Text(summary(list))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .trailing)

            if dynamicTypeSize.isAccessibilitySize {
                calendarCard(range, stats)
                dayList(list)
            } else {
                HStack(alignment: .top, spacing: 14) {
                    calendarCard(range, stats)
                        .containerRelativeFrame(.horizontal) { width, _ in min(width, 700) * 0.57 }
                    dayList(list)
                        .padding(.top, 10)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 32)
        .frame(maxWidth: 700)
        .frame(maxWidth: .infinity)
        .onChange(of: showsWholeMonth) { offset = 0; pickedDay = nil }
    }

    private var bestStreak: Int { habits.filter(\.isActiveStatus).map(\.currentStreak).max() ?? 0 }

    /// "0 of 3 done today · 73% this month", for the chosen day and its month.
    private func summary(_ list: [Habit]) -> String {
        let done = list.filter { HabitActions.isDone($0, on: selected) }.count
        let due = list.filter { !HabitActions.isSkipped($0, on: selected) }.count
        let day = selected == today ? "today" : "on \(selected.formatted(.dateTime.month(.abbreviated).day()))"
        var text = "\(done) of \(due) done \(day)"

        if let interval = calendar.dateInterval(of: .month, for: selected),
           let last = calendar.date(byAdding: .day, value: -1, to: interval.end) {
            let month = ReportRange(start: interval.start, end: calendar.startOfDay(for: last))
            let stats = ReportStats.habits(habits, in: month).map { ReportStats.stats(for: $0, in: month) }
            let monthDue = stats.reduce(0) { $0 + $1.due }
            if monthDue > 0 {
                let rate = Double(stats.reduce(0) { $0 + $1.done }) / Double(monthDue)
                let name = calendar.isDate(selected, equalTo: today, toGranularity: .month)
                    ? "this month" : "in \(selected.formatted(.dateTime.month(.wide)))"
                text += " · \(ReportStats.percent(min(1, rate))) \(name)"
            }
        }
        return text
    }

    // MARK: Calendar

    /// The month the card names; in Week view, the one the week's middle falls in.
    private var shownMonth: Date {
        if showsWholeMonth { return ReportRange.month(offset: offset).start }
        let week = ReportRange.week(offset: offset)
        return calendar.date(byAdding: .day, value: 3, to: week.start) ?? week.start
    }

    /// One week, or six whole weeks so the card keeps its height from month to month.
    private var visibleRange: ReportRange {
        guard showsWholeMonth else { return .week(offset: offset) }
        let first = shownMonth
        let start = calendar.dateInterval(of: .weekOfYear, for: first)?.start ?? first
        return ReportRange(start: start, end: calendar.date(byAdding: .day, value: 41, to: start) ?? start)
    }

    private func calendarCard(_ range: ReportRange, _ stats: [HabitPeriodStats]) -> some View {
        HabitCalendarCard(range: range, shownMonth: shownMonth, stats: stats, selected: selected,
                          fadesOtherMonths: showsWholeMonth, stepName: showsWholeMonth ? "month" : "week",
                          onStep: { step in offset += step },
                          onPick: { pickedDay = $0 == today ? nil : $0 })
    }

    // MARK: The chosen day's habits

    private var dayHabits: [Habit] {
        HabitOrdering.sorted(habits.filter {
            $0.isActiveStatus && calendar.startOfDay(for: $0.startDate) <= selected
                && ($0.isScheduledForDate(selected) || HabitActions.isDone($0, on: selected))
        }, by: .custom, snapshots: [:])
    }

    private func dayList(_ list: [Habit]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(selected == today ? "TODAY:" : selected.formatted(.dateTime.month(.abbreviated).day()).uppercased() + ":")
                .font(.subheadline.weight(.bold))
                .accessibilityAddTraits(.isHeader)
            if list.isEmpty {
                Text("Nothing planned.").font(.subheadline).foregroundStyle(.secondary)
            }
            ForEach(list) { row($0) }
            Button(action: onAdd) {
                HStack(spacing: 6) {
                    Text("Add")
                    Image(systemName: "square.and.pencil").foregroundStyle(red)
                }
                .font(.body)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .accessibilityLabel("Add habit")
            .frame(maxWidth: .infinity, alignment: .trailing)
            Button("All habits", action: onShowAll)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, minHeight: 32, alignment: .trailing)
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(_ habit: Habit) -> some View {
        let isDone = HabitActions.isDone(habit, on: selected)
        return Button {
            // Timed habits are timed today; on past days a tap fills them in
            if habit.type == .duration, selected == today, !isDone { onTimer(habit) } else { onToggle(habit, selected) }
        } label: {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    if isDone {
                        Image(systemName: "checkmark").font(.system(size: 9, weight: .heavy)).foregroundStyle(Ink.fern.color)
                    } else {
                        Circle().fill(selected > today ? Color.secondary : red).frame(width: 7, height: 7)
                    }
                    Text(status(habit, isDone: isDone)).font(.caption).foregroundStyle(.secondary)
                }
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Image(systemName: habit.icon).foregroundStyle(habit.swiftUIColor)
                    Text(habit.name.uppercased())
                        .strikethrough(isDone, color: .secondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                }
                .font(.footnote.weight(.bold))
                .opacity(isDone ? 0.6 : 1)
            }
            .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(selected > today)
        .contextMenu {
            Button { onEdit(habit) } label: { Label("Edit Habit", systemImage: "pencil") }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(habit.name)
        .accessibilityValue(status(habit, isDone: isDone))
    }

    private func status(_ habit: Habit, isDone: Bool) -> String {
        if isDone { return "Done" }
        if HabitActions.isSkipped(habit, on: selected) { return "Skipped" }
        if selected > today { return "Planned" }
        let progress = HabitActions.progress(habit, on: selected)
        if progress.value > 0 { return "\(progress.value) of \(progress.target)" }
        return selected == today ? "Not yet" : "Missed"
    }
}

// MARK: - Shared pieces (also used by Reports → Habits → Month)

/// The newspaper date: a small line, a huge short word with a red full stop, a figure on the
/// right, and the double rule.
struct CalendarMasthead: View {
    let small: String
    let big: String
    let spoken: String
    let icon: String
    let number: Int
    let numberLabel: String
    var bigSize: CGFloat = 68

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: -6) {
                    Text(small).font(.system(.title2, design: .serif).weight(.heavy))
                    (Text(big.uppercased()) + Text(".").foregroundStyle(Ink.tomato.color))
                        .font(.system(size: bigSize, weight: .black, design: .serif))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spoken)
                .accessibilityAddTraits(.isHeader)
                Spacer()
                VStack(spacing: 2) {
                    Image(systemName: icon).font(.title2.weight(.semibold))
                    Text("\(number)").font(.system(.title, design: .serif).weight(.heavy))
                }
                .padding(.bottom, 10)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(numberLabel): \(number)")
            }
            VStack(spacing: 3) {
                Rectangle().frame(height: 3)
                Rectangle().frame(height: 1)
            }
            .accessibilityHidden(true)
        }
    }
}

/// The outlined calendar: days fill in as habits get done, with a dot per habit in its colour.
struct HabitCalendarCard: View {
    /// Whole weeks.
    let range: ReportRange
    let shownMonth: Date
    let stats: [HabitPeriodStats]
    /// The day whose week is highlighted, if any.
    let selected: Date?
    var fadesOtherMonths = true
    var stepName = "month"
    /// -1 or +1. nil = no arrows and no swiping; the card shows the year instead.
    var onStep: ((Int) -> Void)?
    let onPick: (Date) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let calendar = Calendar.app
    private let red = Ink.tomato.color
    private var today: Date { calendar.startOfDay(for: Date()) }

    var body: some View {
        let days = range.days
        return VStack(spacing: 8) {
            HStack(spacing: 2) {
                if onStep == nil { Image(systemName: "calendar").font(.subheadline.weight(.semibold)).padding(.trailing, 4) }
                Text(shownMonth.formatted(.dateTime.month(.abbreviated))).font(.headline)
                if let onStep {
                    year.padding(.leading, 4)
                    Spacer(minLength: 0)
                    stepButton("chevron.left", "Previous \(stepName)") { onStep(-1) }
                    stepButton("chevron.right", "Next \(stepName)") { onStep(1) }
                } else {
                    Spacer(minLength: 0)
                    year
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            HStack(spacing: 0) {
                ForEach(days.prefix(7), id: \.self) { day in
                    Text(weekdayLetter(day))
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(isSunday(day) ? red : .secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)
            VStack(spacing: 2) {
                ForEach(0..<(days.count / 7), id: \.self) { week in
                    let row = week * 7..<week * 7 + 7
                    HStack(spacing: 0) {
                        ForEach(row, id: \.self) { index in dayCell(days[index], index: index, stats) }
                    }
                    .background {
                        if let selected, days[row].contains(selected) {
                            Capsule().fill(Color.primary.opacity(0.08)).padding(.vertical, 1)
                        }
                    }
                }
            }
        }
        .padding(10)
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Color.primary, lineWidth: 1.5))
        .contentShape(Rectangle())
        .simultaneousGesture(DragGesture(minimumDistance: 30).onEnded { value in
            guard abs(value.translation.width) > abs(value.translation.height) * 1.5 else { return }
            if let onStep { step { onStep(value.translation.width < 0 ? 1 : -1) } }
        })
    }

    private func dayCell(_ day: Date, index: Int, _ stats: [HabitPeriodStats]) -> some View {
        let done = stats.filter { $0.marks[index] == .done }.map(\.habit)
        let totals = ReportStats.dayTotals(stats, dayIndex: index)
        let fraction = totals.due > 0 ? Double(totals.done) / Double(totals.due) : 0
        let isToday = day == today
        let isOutside = fadesOtherMonths && !calendar.isDate(day, equalTo: shownMonth, toGranularity: .month)
        return Button {
            withAnimation(reduceMotion ? nil : .snappy) { onPick(day) }
        } label: {
            VStack(spacing: 2) {
                Text("\(calendar.component(.day, from: day))")
                    .font(.footnote.weight(isToday || day == selected ? .bold : .medium).monospacedDigit())
                    .foregroundStyle(isToday ? Color.white : isSunday(day) ? red : .primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: 25, height: 25)
                    .background {
                        if isToday {
                            Circle().fill(red)
                        } else if !done.isEmpty {
                            // Deeper as more of the day got done
                            Circle().fill(Ink.tangerine.color.opacity(0.15 + 0.35 * fraction))
                        }
                    }
                    .overlay {
                        if day == selected, !isToday { Circle().strokeBorder(Color.primary, lineWidth: 1.5) }
                    }
                HStack(spacing: 2) {
                    ForEach(done.prefix(3)) { habit in
                        Circle().fill(habit.swiftUIColor).frame(width: 4, height: 4)
                    }
                }
                .frame(height: 4)
            }
            .opacity(isOutside ? 0.35 : 1)
            .frame(maxWidth: .infinity, minHeight: 36)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).month(.wide).day()))
        .accessibilityValue(day > today ? "" : "\(totals.done) of \(totals.due) done")
        .accessibilityAddTraits(day == selected ? .isSelected : [])
    }

    private var year: some View {
        Text(shownMonth.formatted(.dateTime.year())).font(.headline).foregroundStyle(.secondary)
    }

    private func isSunday(_ day: Date) -> Bool { calendar.component(.weekday, from: day) == 1 }

    private func step(_ change: () -> Void) {
        withAnimation(reduceMotion ? nil : .snappy) { change() }
    }

    private func stepButton(_ icon: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button { step(action) } label: {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
                .frame(width: 30, height: 32)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
