//
//  MonthReportView.swift
//  HabitTracking
//
//  Reports → Habits → Month: headline with the change from last month, a bar per day,
//  three key numbers, then a coloured card per week of the month (newest first): a
//  bar per day stacked from the habits done that day, and a bar per habit.
//

import SwiftUI

struct MonthReport {
    let range: ReportRange
    let stats: [HabitPeriodStats]
    let previousRate: Double?

    init(habits: [Habit], range: ReportRange, previous: ReportRange) {
        self.range = range
        let relevant = ReportStats.habits(habits, in: range)
        self.stats = relevant.map { ReportStats.stats(for: $0, in: range) }
        let prev = ReportStats.habits(habits, in: previous).map { ReportStats.stats(for: $0, in: previous) }
        let prevDue = prev.reduce(0) { $0 + $1.due }
        self.previousRate = prevDue > 0 ? Double(prev.reduce(0) { $0 + $1.done }) / Double(prevDue) : nil
    }

    var done: Int { stats.reduce(0) { $0 + $1.done } }
    var due: Int { stats.reduce(0) { $0 + $1.due } }
    var rate: Double { due > 0 ? Double(done) / Double(due) : 0 }

    /// Days of the month so far.
    var elapsedDays: Int {
        let today = Calendar.app.startOfDay(for: Date())
        return range.days.filter { $0 <= today }.count
    }

    var leader: HabitPeriodStats? { stats.max { ($0.done, $0.rate) < ($1.done, $1.rate) } }

    var title: String {
        guard due > 0 else { return "No habits due this month yet" }
        var text = "You're at \(ReportStats.percent(rate)) this month"
        if let previousRate {
            let change = Int((rate * 100).rounded()) - Int((previousRate * 100).rounded())
            if change > 0 { text += ", up from \(ReportStats.percent(previousRate))" }
            else if change < 0 { text += ", down from \(ReportStats.percent(previousRate))" }
            else { text += ", same as last month" }
        }
        return text
    }

    var subtitle: String? {
        guard let leader, leader.done > 0 else { return nil }
        return "\(leader.habit.name) leads with \(leader.done) of \(max(leader.dueAllRange, leader.done)) days."
    }

    func doneHabits(dayIndex: Int) -> [Habit] {
        stats.filter { $0.marks[dayIndex] == .done }.map(\.habit)
    }

    /// Weeks overlapping the month, newest first, each clipped to the month and to today.
    var weeks: [ReportRange] {
        let calendar = Calendar.app
        let today = calendar.startOfDay(for: Date())
        var result: [ReportRange] = []
        var day = range.start
        while day <= range.end && day <= today {
            let interval = calendar.dateInterval(of: .weekOfYear, for: day)!
            let weekEnd = calendar.startOfDay(for: calendar.date(byAdding: .day, value: -1, to: interval.end)!)
            result.append(ReportRange(start: interval.start, end: weekEnd))
            day = interval.end
        }
        return result.reversed()
    }
}

/// A day's done habits stacked from the bottom, one block per habit in its own colour and always
/// in the same order. A full bar means everything due that day was done.
struct HabitStack: View {
    let habits: [Habit]
    let due: Int
    var gap: CGFloat = 1.5
    var radius: CGFloat = 3
    var showsIcons = false

    var body: some View {
        GeometryReader { geo in
            let slot = geo.size.height / CGFloat(max(due, habits.count, 1))
            let spacing = min(gap, slot * 0.25)
            VStack(spacing: spacing) {
                ForEach(habits.reversed()) { habit in
                    RoundedRectangle(cornerRadius: min(radius, slot / 3), style: .continuous)
                        .fill(habit.swiftUIColor)
                        .overlay {
                            if showsIcons, slot >= 14 {
                                Image(systemName: habit.icon)
                                    .font(.system(size: min(11, slot * 0.6), weight: .bold))
                                    .foregroundStyle(.white)
                            }
                        }
                        .frame(height: slot - spacing)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        }
    }
}

/// One bar per day, stacked from the habits done; future days are dots.
struct MonthBars: View {
    let report: MonthReport

    var body: some View {
        let days = report.range.days
        let today = Calendar.app.startOfDay(for: Date())
        VStack(spacing: 6) {
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(days.indices, id: \.self) { index in
                    let t = ReportStats.dayTotals(report.stats, dayIndex: index)
                    Group {
                        if days[index] > today {
                            Circle().fill(Color.secondary.opacity(0.4)).frame(width: 3, height: 3)
                        } else if t.done == 0 {
                            RoundedRectangle(cornerRadius: 2).fill(Color.secondary.opacity(0.3)).frame(height: 3)
                        } else {
                            HabitStack(habits: report.doneHabits(dayIndex: index), due: t.due, gap: 1, radius: 2)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .bottom)
                }
            }
            .frame(height: 72, alignment: .bottom)
            HStack {
                ForEach([1, 8, 15, 22, days.count], id: \.self) { day in
                    Text("\(day)").font(.caption2).foregroundStyle(.secondary)
                    if day != days.count { Spacer() }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(report.done) of \(report.due) habits done this month")
    }
}

struct MonthReportBody: View {
    let report: MonthReport
    @State private var expandedWeek: Date?
    @State private var thisWeekCompact = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            keyNumbers
            ForEach(Array(report.weeks.enumerated()), id: \.element.start) { index, week in
                weekCard(week, index: index)
            }
        }
    }

    private var keyNumbers: some View {
        let perDay = report.elapsedDays > 0 ? Double(report.done) / Double(report.elapsedDays) : 0
        let longest = report.stats.map(\.bestRunInRange).max() ?? 0
        return HStack(alignment: .top) {
            number(String(format: "%.1f", perDay), "done a day")
            Spacer()
            number("\(report.done)/\(report.due)", "habits done")
            Spacer()
            number("\(longest) \(longest == 1 ? "day" : "days")", "longest streak")
        }
    }

    private func number(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(.system(.title3, design: .serif).weight(.bold))
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private func weekTitle(_ index: Int) -> String {
        if index == 0, report.weeks.first.map({ $0.days.contains { Calendar.app.isDateInToday($0) } }) == true { return "This week" }
        if index == 1 || (index == 0) { return index == 0 ? "This week" : "Last week" }
        if index == report.weeks.count - 1 { return "First week" }
        return "Week of \(report.weeks[index].start.formatted(.dateTime.day().month(.abbreviated)))"
    }

    /// One colour per week, counted from the month's first week so a week keeps its colour.
    private static let weekInks: [Ink] = [.sky, .rose, .teal, .violet, .tangerine, .fern]

    @ViewBuilder
    private func weekCard(_ week: ReportRange, index: Int) -> some View {
        // Only the days of this week that fall in the month
        let inMonth = ReportRange(start: max(week.start, report.range.start), end: min(week.end, report.range.end))
        let stats = report.stats.map { ReportStats.stats(for: $0.habit, in: inMonth) }.filter { $0.dueAllRange > 0 || $0.done > 0 }
        let done = stats.reduce(0) { $0 + $1.done }
        let due = stats.reduce(0) { $0 + $1.due }
        let color = Self.weekInks[(report.weeks.count - 1 - index) % Self.weekInks.count].color
        let isNewest = index == 0
        let showAll = isNewest ? !thisWeekCompact : expandedWeek == week.start
        let ordered = stats.sorted { $0.rate > $1.rate }
        let shown = showAll ? ordered : Array(Set([ordered.first, ordered.last].compactMap { $0 }.map(\.id)))
            .compactMap { id in ordered.first { $0.id == id } }
            .sorted { $0.rate > $1.rate }

        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(weekTitle(index)).font(.system(.headline, design: .serif))
                    Text(inMonth.weekTitle).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(due > 0 ? ReportStats.percent(Double(done) / Double(due)) : "–")
                        .font(.system(.headline, design: .serif))
                    Text("\(done) of \(due) done").font(.caption).foregroundStyle(.secondary)
                }
            }
            dayRectangles(week: week, color: color)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], alignment: .leading, spacing: 10) {
                ForEach(shown) { habitBar($0) }
            }
            if stats.count > 2 {
                Button {
                    withAnimation(.snappy) {
                        if isNewest { thisWeekCompact.toggle() }
                        else { expandedWeek = expandedWeek == week.start ? nil : week.start }
                    }
                } label: {
                    Text(showAll ? "Show best and weakest only" : "Show all \(stats.count) habits")
                        .font(.caption.weight(.semibold))
                        .underline()
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .background {
            let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
            shape.fill(Color.cardBackground(for: colorScheme))
            shape.fill(color.opacity(colorScheme == .dark ? 0.2 : 0.16))
            shape.strokeBorder(color.opacity(0.35), lineWidth: 1)
        }
    }

    /// The week's 7 days as a bar chart: each bar is stacked from the habits done that day.
    /// Days to come, and days outside the month, are hollow.
    private func dayRectangles(week: ReportRange, color: Color) -> some View {
        let today = Calendar.app.startOfDay(for: Date())
        return HStack(spacing: 5) {
            ForEach(week.days, id: \.self) { (day: Date) in
                let isOpen: Bool = day < report.range.start || day > report.range.end || day > today
                dayRectangle(day, isOpen: isOpen, isToday: day == today, color: color)
            }
        }
    }

    private func dayRectangle(_ day: Date, isOpen: Bool, isToday: Bool, color: Color) -> some View {
        let shape = RoundedRectangle(cornerRadius: 6, style: .continuous)
        let t: (done: Int, due: Int) = isOpen ? (0, 0) : dayTotals(day)
        let habits: [Habit] = isOpen ? [] : doneHabits(on: day)
        return VStack(spacing: 4) {
            Text(isOpen || t.due == 0 ? " " : "\(t.done)/\(t.due)")
                .font(.caption2.weight(.semibold).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            ZStack {
                if !isOpen {
                    shape.fill(color.opacity(0.18))
                    HabitStack(habits: habits, due: t.due, showsIcons: true).padding(3)
                }
                shape.strokeBorder(isToday ? Color.primary.opacity(0.8) : color.opacity(0.35), lineWidth: isToday ? 1.5 : 1)
            }
            .frame(height: 130)
            Text(weekdayLetter(day))
                .font(.caption2.weight(isToday ? .heavy : .semibold))
                .foregroundStyle(isOpen ? .tertiary : .primary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(dayLabel(day, isOpen: isOpen, totals: t, habits: habits))
    }

    private func doneHabits(on day: Date) -> [Habit] {
        guard let index = report.range.days.firstIndex(of: day) else { return [] }
        return report.doneHabits(dayIndex: index)
    }

    private func dayLabel(_ day: Date, isOpen: Bool, totals: (done: Int, due: Int), habits: [Habit]) -> String {
        let name = day.formatted(.dateTime.weekday(.wide).day().month(.wide))
        guard !isOpen else { return name }
        let done = habits.isEmpty ? "" : ": " + habits.map(\.name).formatted(.list(type: .and))
        return "\(name), \(totals.done) of \(totals.due) done\(done)"
    }

    private func dayTotals(_ day: Date) -> (done: Int, due: Int) {
        guard let index = report.range.days.firstIndex(of: day) else { return (0, 0) }
        return ReportStats.dayTotals(report.stats, dayIndex: index)
    }

    private func habitBar(_ stats: HabitPeriodStats) -> some View {
        let color = stats.habit.swiftUIColor
        let total = max(stats.dueAllRange, stats.done, 1)
        return VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: stats.habit.icon).font(.caption).foregroundStyle(color)
                Text(stats.habit.name).font(.caption.weight(.medium)).lineLimit(1)
            }
            HStack(spacing: 6) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2).fill(color.opacity(0.22))
                        RoundedRectangle(cornerRadius: 2).fill(color).frame(width: geo.size.width * CGFloat(min(1, Double(stats.done) / Double(total))))
                    }
                }
                .frame(height: 5)
                Text("\(stats.done)/\(total)").font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(stats.habit.name): \(stats.done) of \(total)")
    }
}
