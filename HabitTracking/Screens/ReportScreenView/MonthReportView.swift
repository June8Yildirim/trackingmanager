//
//  MonthReportView.swift
//  HabitTracking
//
//  Reports → Habits → Month: headline with the change from last month, a bar per day,
//  three key numbers, then each week of the month (newest first) with its day pills and
//  a bar per habit.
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
        let today = Calendar.current.startOfDay(for: Date())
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

    /// Weeks overlapping the month, newest first, each clipped to the month and to today.
    var weeks: [ReportRange] {
        let calendar = Calendar.current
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

/// One bar per day: height = share done; future days are dots.
struct MonthBars: View {
    let report: MonthReport

    var body: some View {
        let days = report.range.days
        let today = Calendar.current.startOfDay(for: Date())
        VStack(spacing: 6) {
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(days.indices, id: \.self) { index in
                    let t = ReportStats.dayTotals(report.stats, dayIndex: index)
                    let fraction = t.due > 0 ? CGFloat(t.done) / CGFloat(t.due) : 0
                    Group {
                        if days[index] > today {
                            Circle().fill(Color.secondary.opacity(0.4)).frame(width: 3, height: 3)
                        } else {
                            Capsule()
                                .fill(days[index] == today ? Color.primary.opacity(0.85) : Color.accent.opacity(0.35 + 0.65 * fraction))
                                .frame(height: max(4, 56 * fraction))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .bottom)
                }
            }
            .frame(height: 56, alignment: .bottom)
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
            Divider()
            ForEach(Array(report.weeks.enumerated()), id: \.element.start) { index, week in
                weekSection(week, index: index)
                if index < report.weeks.count - 1 { Divider() }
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
        if index == 0, report.weeks.first.map({ $0.days.contains { Calendar.current.isDateInToday($0) } }) == true { return "This week" }
        if index == 1 || (index == 0) { return index == 0 ? "This week" : "Last week" }
        if index == report.weeks.count - 1 { return "First week" }
        return "Week of \(report.weeks[index].start.formatted(.dateTime.day().month(.abbreviated)))"
    }

    @ViewBuilder
    private func weekSection(_ week: ReportRange, index: Int) -> some View {
        // Only the days of this week that fall in the month
        let inMonth = ReportRange(start: max(week.start, report.range.start), end: min(week.end, report.range.end))
        let stats = report.stats.map { ReportStats.stats(for: $0.habit, in: inMonth) }.filter { $0.dueAllRange > 0 || $0.done > 0 }
        let done = stats.reduce(0) { $0 + $1.done }
        let due = stats.reduce(0) { $0 + $1.due }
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
            dayPills(week: week, stats: stats)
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
                        .foregroundStyle(Color.accent)
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// The week's 7 days as pills: deeper colour = more done; days outside the month are hollow.
    private func dayPills(week: ReportRange, stats: [HabitPeriodStats]) -> some View {
        let today = Calendar.current.startOfDay(for: Date())
        return HStack(spacing: 6) {
            ForEach(week.days, id: \.self) { (day: Date) in
                let inMonth: Bool = day >= report.range.start && day <= report.range.end
                let t: (done: Int, due: Int) = dayTotals(day)
                let fraction: Double = t.due > 0 ? Double(t.done) / Double(t.due) : 0
                ZStack {
                    if !inMonth || day > today {
                        Capsule().strokeBorder(Color.secondary.opacity(0.3), lineWidth: 1)
                    } else {
                        Capsule().fill(Color.accent.opacity(0.18 + 0.72 * fraction))
                        if day == today { Capsule().strokeBorder(Color.primary.opacity(0.8), lineWidth: 1.5) }
                    }
                    Text(weekdayLetter(day))
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(fraction > 0.6 && inMonth ? Color.white : Color.secondary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide))): \(t.done) of \(t.due)")
            }
        }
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
                        Capsule().fill(color.opacity(0.18))
                        Capsule().fill(color).frame(width: geo.size.width * CGFloat(min(1, Double(stats.done) / Double(total))))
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
