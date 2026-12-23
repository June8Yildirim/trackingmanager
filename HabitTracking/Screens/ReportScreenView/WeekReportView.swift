//
//  WeekReportView.swift
//  HabitTracking
//
//  Reports → Habits → Week: the week's headline and daily bars (shown in the header next to
//  the tab rail), then "Going well" and "Slipping" habit cards.
//

import SwiftUI

struct WeekReport {
    let range: ReportRange
    let stats: [HabitPeriodStats]

    init(habits: [Habit], range: ReportRange) {
        self.range = range
        self.stats = ReportStats.habits(habits, in: range).map { ReportStats.stats(for: $0, in: range) }
    }

    var isCurrent: Bool { range.days.contains { Calendar.current.isDateInToday($0) } }
    var totalDone: Int { stats.reduce(0) { $0 + $1.done } }
    var totalDue: Int { stats.reduce(0) { $0 + $1.dueAllRange } }

    var goingWell: [HabitPeriodStats] {
        stats.filter { $0.rate >= 0.6 && $0.done > 0 }.sorted { ($0.rate, $0.habit.currentStreak) > ($1.rate, $1.habit.currentStreak) }
    }
    var slipping: [HabitPeriodStats] {
        stats.filter { !($0.rate >= 0.6 && $0.done > 0) && $0.due > 0 }.sorted { $0.rate < $1.rate }
    }

    /// The past day with the best share done.
    var bestDayIndex: Int? {
        var best: (index: Int, rate: Double)?
        for index in range.days.indices {
            let t = ReportStats.dayTotals(stats, dayIndex: index)
            guard t.due > 0 else { continue }
            let rate = Double(t.done) / Double(t.due)
            if best == nil || rate > best!.rate { best = (index, rate) }
        }
        // No best day until something's been done
        guard let best, best.rate > 0 else { return nil }
        return best.index
    }

    func doneHabits(dayIndex: Int) -> [Habit] {
        stats.filter { $0.marks[dayIndex] == .done }.map(\.habit)
    }

    var title: String {
        guard totalDue > 0 else { return "No habits due this week" }
        return "\(totalDone) of \(totalDue) habits done\(isCurrent ? " so far" : "")"
    }

    var subtitle: String? {
        var parts: [String] = []
        if let best = bestDayIndex {
            parts.append("Best day: \(range.days[best].formatted(.dateTime.weekday(.wide))).")
        }
        let slip = slipping.count
        if slip > 0 { parts.append("\(slip) \(slip == 1 ? "habit is" : "habits are") slipping.") }
        else if totalDone > 0 { parts.append("Nothing slipping. Nice.") }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }
}

/// The 7 daily bars, stacked from the habits done in their own colours; what was missed stays
/// pale, today is outlined and future days are empty.
struct WeekBars: View {
    let report: WeekReport

    var body: some View {
        let days = report.range.days
        let best = report.bestDayIndex
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(days.indices, id: \.self) { index in
                    let t = ReportStats.dayTotals(report.stats, dayIndex: index)
                    let isToday = Calendar.current.isDateInToday(days[index])
                    let isFuture = days[index] > Calendar.current.startOfDay(for: Date())
                    VStack(spacing: 4) {
                        Text(index == best ? "\(t.done) of \(t.due)" : " ")
                            .font(.system(size: 9, weight: .semibold))
                            .lineLimit(1)
                            .fixedSize()
                        bar(habits: report.doneHabits(dayIndex: index), due: t.due, isToday: isToday, isFuture: isFuture)
                            .frame(height: 112)
                        Text(weekdayLetter(days[index]))
                            .font(.caption2.weight(isToday ? .bold : .regular))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(days[index].formatted(.dateTime.weekday(.wide))): \(t.done) of \(t.due) done")
                }
            }
            legend
        }
    }

    private func bar(habits: [Habit], due: Int, isToday: Bool, isFuture: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 7, style: .continuous)
        return ZStack {
            if isFuture || due == 0 {
                shape.strokeBorder(Color.secondary.opacity(0.25), lineWidth: 1)
            } else {
                shape.fill(Color.secondary.opacity(0.16))
                HabitStack(habits: habits, due: due, showsIcons: true).padding(3)
                if isToday { shape.strokeBorder(Color.primary.opacity(0.7), lineWidth: 1.5) }
            }
        }
        .animation(.snappy, value: habits.count)
    }

    private var legend: some View {
        HStack(spacing: 12) {
            HStack(spacing: 4) {
                HStack(spacing: 1) {
                    ForEach([Ink.teal, .marigold, .violet]) { ink in
                        RoundedRectangle(cornerRadius: 1).fill(ink.color).frame(width: 4, height: 9)
                    }
                }
                Text("Done, by habit")
            }
            legendItem(Color.secondary.opacity(0.25), "Missed")
            HStack(spacing: 4) {
                RoundedRectangle(cornerRadius: 2).strokeBorder(Color.primary.opacity(0.7), lineWidth: 1.2).frame(width: 9, height: 9)
                Text("Today")
            }
            HStack(spacing: 4) {
                Circle().fill(Color.secondary).frame(width: 3, height: 3)
                Text("Nothing due")
            }
        }
        .font(.caption2)
        .foregroundStyle(.secondary)
    }

    private func legendItem(_ color: Color, _ text: String) -> some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 2).fill(color).frame(width: 9, height: 9)
            Text(text)
        }
    }
}

/// "Going well" and "Slipping", below the header.
struct WeekReportBody: View {
    let report: WeekReport

    var body: some View {
        let days = report.range.days
        VStack(alignment: .leading, spacing: 12) {
            if report.stats.isEmpty {
                ContentUnavailableView("No habits this week", systemImage: "square.stack",
                                       description: Text("Add a habit to see how your week goes."))
            }
            if !report.goingWell.isEmpty {
                ReportSectionTitle(text: "Going well")
                let hero = report.goingWell.max { $0.habit.currentStreak < $1.habit.currentStreak }!
                WeekHabitCard(stats: hero, days: days, isHero: true)
                grid(report.goingWell.filter { $0.id != hero.id }, days: days)
            }
            if !report.slipping.isEmpty {
                ReportSectionTitle(text: "Slipping")
                grid(report.slipping, days: days, slipping: true)
            }
        }
    }

    private func grid(_ items: [HabitPeriodStats], days: [Date], slipping: Bool = false) -> some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            ForEach(items) { WeekHabitCard(stats: $0, days: days, slipping: slipping) }
        }
    }
}

struct WeekHabitCard: View {
    let stats: HabitPeriodStats
    let days: [Date]
    var isHero = false
    var slipping = false
    @Environment(\.colorScheme) private var colorScheme

    private var color: Color { stats.habit.swiftUIColor }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: stats.habit.icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(color)
                    .frame(width: 30, height: 30)
                    .background(color.opacity(0.15), in: Circle())
                Text(stats.habit.name)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if isHero, stats.habit.currentStreak > 0 {
                    Text("Longest streak")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(color)
                }
            }
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(stats.done)")
                    .font(.system(size: isHero ? 30 : 24, weight: .bold, design: .serif))
                Text("of \(max(stats.dueAllRange, stats.done)) days")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if let note {
                Text(note)
                    .font(.caption.weight(slipping ? .semibold : .regular))
                    .foregroundStyle(slipping ? Color.red.opacity(0.85) : .secondary)
            }
            DayMarksRow(marks: stats.marks, days: days, color: color, size: isHero ? 18 : 12, wide: isHero)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardBackground(for: colorScheme), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(alignment: .leading) {
            UnevenRoundedRectangle(topLeadingRadius: 14, bottomLeadingRadius: 14, style: .continuous)
                .fill(color)
                .frame(width: 3)
        }
        .accessibilityElement(children: .combine)
    }

    private var note: String? {
        if slipping {
            if stats.missedInARow >= 2 { return "Missed \(stats.missedInARow) in a row" }
            if stats.missedInARow == 1 { return "Missed last time" }
            return nil
        }
        if isHero, stats.habit.currentStreak > 1 { return "\(stats.habit.currentStreak) days in a row" }
        return nil
    }
}
