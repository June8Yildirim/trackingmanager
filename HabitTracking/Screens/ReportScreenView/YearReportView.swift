//
//  YearReportView.swift
//  HabitTracking
//
//  Reports → Habits → Year: how steady you've been month by month (12 bars), then each
//  habit's latest month against three months earlier, with a mini 4-month chart.
//  Reports → Mood → Year: good days per month, plus what good days have in common.
//

import SwiftUI

extension ReportRange {
    static func year(offset: Int, calendar: Calendar = .app) -> ReportRange {
        let today = calendar.startOfDay(for: Date())
        let base = calendar.date(byAdding: .year, value: offset, to: today) ?? today
        let interval = calendar.dateInterval(of: .year, for: base)!
        let last = calendar.date(byAdding: .day, value: -1, to: interval.end)!
        return ReportRange(start: interval.start, end: calendar.startOfDay(for: last))
    }

    /// The 12 months of the year this range starts in.
    var months: [ReportRange] {
        (0..<12).compactMap { i in
            guard let first = calendar.date(byAdding: .month, value: i, to: start),
                  let interval = calendar.dateInterval(of: .month, for: first),
                  let last = calendar.date(byAdding: .day, value: -1, to: interval.end) else { return nil }
            return ReportRange(start: interval.start, end: calendar.startOfDay(for: last))
        }
    }

    var hasStarted: Bool { start <= calendar.startOfDay(for: Date()) }
}

private func monthName(_ range: ReportRange, short: Bool = true) -> String {
    range.start.formatted(.dateTime.month(short ? .abbreviated : .wide))
}

// MARK: - Habits

struct YearReport {
    let year: ReportRange
    let months: [ReportRange]
    /// Rate per month, nil for months that haven't started or had nothing due.
    let monthRates: [Double?]
    let habitRows: [Row]
    /// Each month's rate split by habit: the shares of a month add up to its rate.
    let monthShares: [[HabitShare]]

    struct Row: Identifiable {
        let habit: Habit
        let rates: [Double?]          // per month
        let yearRate: Double
        var id: UUID { habit.id }
    }

    init(habits: [Habit], year: ReportRange) {
        self.year = year
        self.months = year.months
        let relevant = ReportStats.habits(habits, in: year)
        var perMonth: [[HabitPeriodStats]] = []
        for month in months {
            perMonth.append(month.hasStarted ? relevant.map { ReportStats.stats(for: $0, in: month) } : [])
        }
        self.monthRates = perMonth.map { stats in
            let due = stats.reduce(0) { $0 + $1.due }
            return due > 0 ? Double(stats.reduce(0) { $0 + $1.done }) / Double(due) : nil
        }
        self.monthShares = perMonth.map { stats in
            let due = stats.reduce(0) { $0 + $1.due }
            guard due > 0 else { return [] }
            return stats.filter { $0.done > 0 }.map { HabitShare(habit: $0.habit, share: Double($0.done) / Double(due)) }
        }
        self.habitRows = relevant.enumerated().map { index, habit in
            let rates: [Double?] = perMonth.map { stats in
                guard index < stats.count, stats[index].due > 0 else { return nil }
                return stats[index].rate
            }
            let done = perMonth.reduce(0) { $0 + (index < $1.count ? $1[index].done : 0) }
            let due = perMonth.reduce(0) { $0 + (index < $1.count ? $1[index].due : 0) }
            return Row(habit: habit, rates: rates, yearRate: due > 0 ? Double(done) / Double(due) : 0)
        }
    }

    /// The latest month with data.
    var latestIndex: Int? { monthRates.lastIndex { $0 != nil } }

    /// The month three before the latest (or the earliest with data).
    var compareIndex: Int? {
        guard let latest = latestIndex else { return nil }
        let target = max(0, latest - 3)
        return (target..<latest).first { monthRates[$0] != nil }
    }

    var title: String {
        guard let latest = latestIndex, let now = monthRates[latest] else { return "Nothing to report yet this year" }
        guard let from = compareIndex, let then = monthRates[from] else { return "You're at \(ReportStats.percent(now)) this year" }
        let change = now - then
        if change > 0.04 { return "You're getting steadier each month" }
        if change < -0.04 { return "Your habits slipped a little lately" }
        return "You're holding steady"
    }

    var subtitle: String? {
        guard let latest = latestIndex, let now = monthRates[latest],
              let from = compareIndex, let then = monthRates[from] else { return nil }
        let direction = now > then ? "Up" : (now < then ? "Down" : "Steady")
        let fromText = "\(ReportStats.percent(then)) in \(monthName(months[from], short: false))"
        let toText = "\(ReportStats.percent(now)) in \(monthName(months[latest], short: false))"
        return direction == "Steady" ? "\(toText), the same as \(monthName(months[from], short: false))."
                                     : "\(direction) from \(fromText) to \(toText)."
    }

    var goingWell: [Row] {
        guard let latest = latestIndex else { return [] }
        return habitRows.filter { ($0.rates[latest] ?? 0) >= 0.6 }
            .sorted { ($0.rates[latest] ?? 0) > ($1.rates[latest] ?? 0) }
    }

    var slipping: [Row] {
        guard let latest = latestIndex else { return [] }
        return habitRows.filter { $0.rates[latest] != nil && ($0.rates[latest] ?? 0) < 0.6 }
            .sorted { ($0.rates[latest] ?? 0) < ($1.rates[latest] ?? 0) }
    }
}

/// One habit's part of a month's bar, 0...1 of the bar's full height.
struct HabitShare: Identifiable {
    let habit: Habit
    let share: Double
    var id: UUID { habit.id }
}

/// 12 monthly bars; the latest month is labelled. With `shares`, each bar is stacked from the
/// habits in their own colours; otherwise it's one tint, darkest for the latest month.
struct YearBars: View {
    let rates: [Double?]
    let months: [ReportRange]
    var tint: Color = .accent
    var shares: [[HabitShare]]?

    var body: some View {
        let latest = rates.lastIndex { $0 != nil }
        HStack(alignment: .bottom, spacing: 5) {
            ForEach(rates.indices, id: \.self) { index in
                VStack(spacing: 4) {
                    Text(index == latest ? ReportStats.percent(rates[index] ?? 0) : " ")
                        .font(.system(size: 9, weight: .semibold))
                        .fixedSize()
                    GeometryReader { geo in
                        let shape = RoundedRectangle(cornerRadius: 6, style: .continuous)
                        ZStack(alignment: .bottom) {
                            if let shares, rates[index] != nil {
                                shape.fill(Color.secondary.opacity(0.16))
                                VStack(spacing: 0) {
                                    ForEach(shares[index].reversed()) { part in
                                        let height = geo.size.height * part.share
                                        Rectangle()
                                            .fill(part.habit.swiftUIColor)
                                            .frame(height: max(0, height - (height > 4 ? 1 : 0)))
                                            .padding(.top, height > 4 ? 1 : 0)
                                    }
                                }
                                .frame(maxHeight: .infinity, alignment: .bottom)
                                .clipShape(shape)
                            } else if let rate = rates[index] {
                                shape.fill(tint.opacity(0.2))
                                shape.fill(tint.opacity(index == latest ? 1 : 0.55))
                                    .frame(height: max(rate > 0 ? 5 : 0, geo.size.height * rate))
                            } else {
                                shape.strokeBorder(tint.opacity(0.22), lineWidth: 1)
                            }
                        }
                    }
                    .frame(height: 90)
                    Text(String(monthName(months[index]).prefix(1)))
                        .font(.caption2.weight(index == latest ? .bold : .regular))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(monthName(months[index], short: false)): \(rates[index].map { ReportStats.percent($0) } ?? "no data")")
            }
        }
    }
}

struct YearReportBody: View {
    let report: YearReport

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if report.latestIndex == nil {
                ContentUnavailableView("Nothing yet this year", systemImage: "chart.bar",
                                       description: Text("Check off habits and your year will fill in here."))
            }
            if !report.goingWell.isEmpty {
                ReportSectionTitle(text: "Going well")
                let best = report.goingWell.max { $0.yearRate < $1.yearRate }!
                YearHabitCard(row: best, report: report, isHero: true)
                grid(report.goingWell.filter { $0.id != best.id })
            }
            if !report.slipping.isEmpty {
                ReportSectionTitle(text: "Slipping")
                grid(report.slipping, slipping: true)
            }
        }
    }

    private func grid(_ rows: [YearReport.Row], slipping: Bool = false) -> some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            ForEach(rows) { YearHabitCard(row: $0, report: report, slipping: slipping) }
        }
    }
}

struct YearHabitCard: View {
    let row: YearReport.Row
    let report: YearReport
    var isHero = false
    var slipping = false
    @Environment(\.colorScheme) private var colorScheme

    private var color: Color { row.habit.swiftUIColor }

    /// The latest month and up to three before it.
    private var window: [Int] {
        guard let latest = report.latestIndex else { return [] }
        return Array(max(0, latest - 3)...latest)
    }

    var body: some View {
        let latest = report.latestIndex ?? 0
        let now = row.rates[latest] ?? 0
        let earlier = window.first.flatMap { $0 == latest ? nil : row.rates[$0] }
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: row.habit.icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(color)
                    .frame(width: 30, height: 30)
                    .background(color.opacity(0.15), in: Circle())
                Text(row.habit.name)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
                Spacer(minLength: 0)
                if isHero {
                    Text("Best this year").font(.caption.weight(.semibold)).foregroundStyle(color)
                }
            }
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(ReportStats.percent(now))
                    .font(.system(size: isHero ? 30 : 24, weight: .bold, design: .serif))
                Text("in \(monthName(report.months[latest]))")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if let earlier, let first = window.first {
                Text("Was \(ReportStats.percent(earlier)) in \(monthName(report.months[first]))")
                    .font(.caption.weight(slipping ? .semibold : .regular))
                    .foregroundStyle(slipping && earlier > now ? Color.red.opacity(0.85) : .secondary)
            }
            miniChart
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

    /// Four months of bars; the latest is solid.
    private var miniChart: some View {
        let latest = report.latestIndex ?? 0
        return HStack(alignment: .bottom, spacing: isHero ? 8 : 5) {
            ForEach(window, id: \.self) { index in
                VStack(spacing: 3) {
                    GeometryReader { geo in
                        let rate = row.rates[index] ?? 0
                        VStack {
                            Spacer(minLength: 0)
                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .fill(color.opacity(index == latest ? 1 : 0.4))
                                .frame(height: max(3, geo.size.height * rate))
                        }
                    }
                    .frame(height: isHero ? 46 : 30)
                    Text(monthName(report.months[index]))
                        .font(.system(size: 9, weight: index == latest ? .bold : .regular))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

// MARK: - Mood

/// Share of logged days that were good, per month.
struct MoodYearReport {
    let year: ReportRange
    let months: [ReportRange]
    let goodShare: [Double?]
    let all: MoodDaysReport

    init(moods: [Mood], habits: [Habit], year: ReportRange) {
        self.year = year
        self.months = year.months
        let calendar = Calendar.current
        self.goodShare = months.map { month in
            let logged = moods.filter { $0.moodDate >= month.start && calendar.startOfDay(for: $0.moodDate) <= month.end }
            guard !logged.isEmpty else { return nil }
            return Double(logged.filter { MoodDaysReport.band($0) == .positive }.count) / Double(logged.count)
        }
        self.all = MoodDaysReport(moods: moods, habits: habits, range: year)
    }

    var title: String {
        guard !all.days.isEmpty else { return "No moods logged this year" }
        return "\(all.goodCount) good \(all.goodCount == 1 ? "day" : "days") out of \(all.days.count)"
    }

    var subtitle: String? {
        guard let best = goodShare.indices.filter({ goodShare[$0] != nil }).max(by: { (goodShare[$0] ?? 0) < (goodShare[$1] ?? 0) }) else { return nil }
        return "\(all.okayCount) okay, \(all.lowCount) low. Best month: \(monthName(months[best], short: false))."
    }
}
