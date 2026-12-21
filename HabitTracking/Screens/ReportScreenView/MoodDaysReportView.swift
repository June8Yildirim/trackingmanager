//
//  MoodDaysReportView.swift
//  HabitTracking
//
//  Reports → Mood → Week / Month: good, okay and low days as a dot plot, and which habits
//  you did more often on good days than on other days.
//

import SwiftUI

struct MoodDaysReport {
    let range: ReportRange
    /// Logged days in the range with their category.
    let days: [(date: Date, category: MoodCategory)]
    let habitRows: [Row]

    struct Row: Identifiable {
        let habit: Habit
        let goodDone: Int, goodDue: Int
        let otherDone: Int, otherDue: Int
        var id: UUID { habit.id }
        var goodRate: Double { goodDue > 0 ? Double(goodDone) / Double(goodDue) : 0 }
        var otherRate: Double { otherDue > 0 ? Double(otherDone) / Double(otherDue) : 0 }
    }

    init(moods: [Mood], habits: [Habit], range: ReportRange) {
        self.range = range
        let calendar = Calendar.current
        let byDay = Dictionary(moods.map { (calendar.startOfDay(for: $0.moodDate), $0) }, uniquingKeysWith: { a, _ in a })
        let logged = range.days.compactMap { day in byDay[day].map { (date: day, category: Self.band($0)) } }
        self.days = logged

        let good = Set(logged.filter { $0.category == .positive }.map(\.date))
        let other = Set(logged.filter { $0.category != .positive }.map(\.date))
        self.habitRows = ReportStats.habits(habits, in: range).compactMap { habit in
            let done = habit.doneDays
            func count(_ set: Set<Date>) -> (Int, Int) {
                let due = set.filter { habit.isOnSchedule($0) || done.contains($0) }
                return (due.filter { done.contains($0) }.count, due.count)
            }
            let g = count(good), o = count(other)
            // Needs a few days on each side and at least one check-in, or the comparison says nothing
            guard g.1 >= 2, o.1 >= 2, g.0 + o.0 > 0 else { return nil }
            return Row(habit: habit, goodDone: g.0, goodDue: g.1, otherDone: o.0, otherDue: o.1)
        }
        .sorted { abs($0.goodRate - $0.otherRate) > abs($1.goodRate - $1.otherRate) }
        .prefix(6)
        .sorted { ($0.goodRate - $0.otherRate) > ($1.goodRate - $1.otherRate) }
    }

    /// Good / okay / low by mood score (4–5, 3, 1–2), the same rule the Summary card uses.
    static func band(_ mood: Mood) -> MoodCategory {
        let score = mood.moodType.score
        if score >= 4 { return .positive }
        if score == 3 { return .neutral }
        return .negative
    }

    var goodCount: Int { days.filter { $0.category == .positive }.count }
    var okayCount: Int { days.filter { $0.category == .neutral }.count }
    var lowCount: Int { days.filter { $0.category == .negative }.count }

    var title: String {
        guard !days.isEmpty else { return "No moods logged yet" }
        return "\(goodCount) good \(goodCount == 1 ? "day" : "days") out of \(days.count)"
    }

    var subtitle: String? {
        guard !days.isEmpty else { return "Log how your days feel to see patterns here." }
        return "\(okayCount) okay, \(lowCount) low."
    }
}

/// Good / Okay / Low rows with a dot on each logged day.
struct MoodDotPlot: View {
    let report: MoodDaysReport

    /// Day 1, 8, 15, 22, 29 for a month; the 1st of each quarter's month for a year.
    private func axisDays(_ days: [Date]) -> [Int] {
        let calendar = Calendar.current
        if days.count > 62 {
            return days.indices.filter { calendar.component(.day, from: days[$0]) == 1
                && [1, 4, 7, 10].contains(calendar.component(.month, from: days[$0])) }
        }
        return days.indices.filter { [1, 8, 15, 22, 29].contains(calendar.component(.day, from: days[$0])) }
    }

    private func axisLabel(_ day: Date, count: Int) -> String {
        count > 62 ? day.formatted(.dateTime.month(.abbreviated)) : "\(Calendar.current.component(.day, from: day))"
    }

    private let rows: [(MoodCategory, String, String, Color)] = [
        (.positive, "Good", "face.smiling", Ink.fern.color),
        (.neutral, "Okay", "face.dashed", Color.secondary),
        (.negative, "Low", "cloud.rain", Ink.indigo.color),
    ]

    var body: some View {
        let all = report.range.days
        VStack(alignment: .leading, spacing: 10) {
            ForEach(rows, id: \.1) { category, label, icon, color in
                HStack(spacing: 8) {
                    Label(label, systemImage: icon)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(color)
                        .frame(width: 64, alignment: .leading)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle().fill(Color.secondary.opacity(0.15)).frame(height: 1)
                            ForEach(report.days.filter { $0.category == category }, id: \.date) { day in
                                let index = all.firstIndex(of: day.date) ?? 0
                                Circle()
                                    .fill(color)
                                    .frame(width: 7, height: 7)
                                    .position(x: geo.size.width * (CGFloat(index) + 0.5) / CGFloat(all.count),
                                              y: geo.size.height / 2)
                            }
                        }
                    }
                    .frame(height: 14)
                }
            }
            HStack {
                // Fixed height: a bare Color.clear would stretch and push the axis down
                Color.clear.frame(width: 64, height: 1)
                if all.count <= 7 {
                    ForEach(all, id: \.self) { day in
                        Text(weekdayLetter(day)).font(.caption2).foregroundStyle(.secondary).frame(maxWidth: .infinity)
                    }
                } else {
                    // Each label sits under its day's dots
                    GeometryReader { geo in
                        ForEach(axisDays(all), id: \.self) { index in
                            Text(axisLabel(all[index], count: all.count))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .fixedSize()
                                .position(x: geo.size.width * (CGFloat(index) + 0.5) / CGFloat(all.count), y: 7)
                        }
                    }
                    .frame(height: 14)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(report.goodCount) good, \(report.okayCount) okay, \(report.lowCount) low days")
    }
}

struct MoodDaysReportBody: View {
    let report: MoodDaysReport

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if report.days.count < 3 {
                ContentUnavailableView("Not enough moods yet", systemImage: "face.smiling",
                                       description: Text("Log your mood on a few more days to see which habits go with your good days."))
            } else if report.habitRows.isEmpty {
                ReportSectionTitle(text: "What your good days have in common")
                Text("No clear pattern yet. Keep checking off habits and logging your mood, and links will show up here.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ReportSectionTitle(text: "What your good days have in common")
                Text("How often you did each habit, across \(report.days.count) logged days. A pattern, not proof.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack(spacing: 14) {
                    legendDot(filled: true, "Good days")
                    legendDot(filled: false, "Other days")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                VStack(spacing: 16) {
                    ForEach(report.habitRows) { row($0) }
                }
                .padding(.top, 4)
            }
        }
    }

    private func legendDot(filled: Bool, _ text: String) -> some View {
        HStack(spacing: 5) {
            Circle()
                .strokeBorder(Ink.fern.color, lineWidth: 1.5)
                .background(Circle().fill(filled ? Ink.fern.color : .clear))
                .frame(width: 9, height: 9)
            Text(text)
        }
    }

    /// Hollow dot = other days, filled dot = good days, joined by a line.
    private func row(_ row: MoodDaysReport.Row) -> some View {
        let color = row.habit.swiftUIColor
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label(row.habit.name, systemImage: row.habit.icon)
                    .font(.subheadline.weight(.medium))
                    .labelStyle(TintedIconLabel(color: color))
                Spacer()
                Text("\(row.goodDone) of \(row.goodDue) vs \(row.otherDone) of \(row.otherDue)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            GeometryReader { geo in
                let w = geo.size.width - 12
                let g = 6 + w * row.goodRate
                let o = 6 + w * row.otherRate
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.secondary.opacity(0.15)).frame(height: 2)
                    Rectangle()
                        .fill(Ink.fern.color.opacity(0.5))
                        .frame(width: abs(g - o), height: 3)
                        .offset(x: min(g, o))
                    Circle().strokeBorder(Color.secondary, lineWidth: 1.5).background(Circle().fill(Color.cardBackground(for: .light)))
                        .frame(width: 12, height: 12).position(x: o, y: 6)
                    Circle().fill(Ink.fern.color).frame(width: 12, height: 12).position(x: g, y: 6)
                }
            }
            .frame(height: 12)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(row.habit.name): done on \(row.goodDone) of \(row.goodDue) good days, \(row.otherDone) of \(row.otherDue) other days")
    }
}

private struct TintedIconLabel: LabelStyle {
    let color: Color
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) {
            configuration.icon.foregroundStyle(color).font(.caption)
            configuration.title
        }
    }
}
